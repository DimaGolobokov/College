using System;
using System.Data.Entity;
using System.Linq;
using System.Windows;
using System.Windows.Controls;
using College.Models;

namespace College
{
    public partial class MainWindow : Window
    {
        private CollegeDBEntities _context = new CollegeDBEntities();

        public MainWindow()
        {
            InitializeComponent();
            LoadData();
        }

        private void LoadData()
        {
            try
            {
                _context.Specialty.Load();
                _context.Discipline.Load();
                _context.Classroom.Load();
                _context.Teacher.Load();
                _context.Curriculum.Load();
                _context.StudyGroup.Load();
                _context.Student.Load();
                _context.Schedule.Load();
                _context.Equipment.Load();
                _context.LibraryItem.Load();

                dgSpecialties.ItemsSource = _context.Specialty.Local;
                dgDisciplines.ItemsSource = _context.Discipline.Local;
                dgClassrooms.ItemsSource = _context.Classroom.Local;
                dgTeachers.ItemsSource = _context.Teacher.Local;
                
                dgCurriculum.ItemsSource = _context.Curriculum.Local;
                colCurriculumSpecialty.ItemsSource = _context.Specialty.Local;
                colCurriculumDiscipline.ItemsSource = _context.Discipline.Local;

                dgGroups.ItemsSource = _context.StudyGroup.Local;
                colGroupSpecialty.ItemsSource = _context.Specialty.Local;

                dgStudents.ItemsSource = _context.Student.Local;
                colStudentGroup.ItemsSource = _context.StudyGroup.Local;

                dgSchedule.ItemsSource = _context.Schedule.Local;
                colSchedGroup.ItemsSource = _context.StudyGroup.Local;
                colSchedDiscipline.ItemsSource = _context.Discipline.Local;
                colSchedTeacher.ItemsSource = _context.Teacher.Local;
                colSchedClassroom.ItemsSource = _context.Classroom.Local;

                cbScheduleGroup.ItemsSource = _context.StudyGroup.Local;
                cbScheduleDiscipline.ItemsSource = _context.Discipline.Local;
                cbScheduleTeacher.ItemsSource = _context.Teacher.Local;
                cbScheduleClassroom.ItemsSource = _context.Classroom.Local;

                dgEquipment.ItemsSource = _context.Equipment.Local;
                colEquipClassroom.ItemsSource = _context.Classroom.Local;

                dgLibrary.ItemsSource = _context.LibraryItem.Local;
            }
            catch (Exception ex)
            {
                MessageBox.Show("Ошибка при загрузке данных: " + ex.Message);
            }
        }

        private void AddSchedule_Click(object sender, RoutedEventArgs e)
        {
            if (cbScheduleGroup.SelectedValue == null || cbScheduleDiscipline.SelectedValue == null ||
                cbScheduleTeacher.SelectedValue == null || cbScheduleClassroom.SelectedValue == null ||
                cbScheduleDay.SelectedItem == null)
            {
                MessageBox.Show("Заполните все поля расписания!");
                return;
            }

            if (!TimeSpan.TryParse(tbStartTime.Text, out TimeSpan start) || !TimeSpan.TryParse(tbEndTime.Text, out TimeSpan end))
            {
                MessageBox.Show("Неверный формат времени!");
                return;
            }

            if (start >= end)
            {
                MessageBox.Show("Время начала должно быть меньше времени окончания!");
                return;
            }

            int groupId = (int)cbScheduleGroup.SelectedValue;
            int teacherId = (int)cbScheduleTeacher.SelectedValue;
            int classroomId = (int)cbScheduleClassroom.SelectedValue;
            byte day = byte.Parse(((ComboBoxItem)cbScheduleDay.SelectedItem).Tag.ToString());

            var conflict = _context.Schedule.Local.FirstOrDefault(s => s.DayOfWeek == day &&
                ((s.TimeStart < end && start < s.TimeEnd)) &&
                (s.StudyGroupID == groupId || s.TeacherID == teacherId || s.ClassroomID == classroomId));

            if (conflict != null)
            {
                string reason = conflict.StudyGroupID == groupId ? "группы" : (conflict.TeacherID == teacherId ? "преподавателя" : "аудитории");
                MessageBox.Show($"Конфликт расписания для {reason}!");
                return;
            }

            var newEntry = new Schedule
            {
                StudyGroupID = groupId,
                DisciplineID = (int)cbScheduleDiscipline.SelectedValue,
                TeacherID = teacherId,
                ClassroomID = classroomId,
                DayOfWeek = day,
                TimeStart = start,
                TimeEnd = end
            };

            _context.Schedule.Add(newEntry);
        }

        private void DeleteSchedule_Click(object sender, RoutedEventArgs e)
        {
            var item = ((FrameworkElement)sender).DataContext as Schedule;
            if (item != null)
            {
                _context.Schedule.Remove(item);
            }
        }

        private void Save_Click(object sender, RoutedEventArgs e)
        {
            try
            {
                _context.SaveChanges();
                MessageBox.Show("Изменения успешно сохранены!");
            }
            catch (Exception ex)
            {
                MessageBox.Show("Ошибка при сохранении: " + (ex.InnerException?.Message ?? ex.Message));
            }
        }
    }
}
