-- phpMyAdmin SQL Dump
-- version 5.2.0
-- https://www.phpmyadmin.net/
--
-- Host: localhost:3306
-- Generation Time: Jan 23, 2026 at 09:15 AM
-- Server version: 8.0.30
-- PHP Version: 8.1.10

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `manajemen_tugas_mahasiswa`
--

-- --------------------------------------------------------

--
-- Table structure for table `tugas`
--

CREATE TABLE `tugas` (
  `id_tugas` int NOT NULL,
  `mata_kuliah` varchar(50) NOT NULL,
  `judul_tugas` varchar(100) NOT NULL,
  `deskripsi` varchar(255) DEFAULT NULL,
  `deadline` date NOT NULL,
  `status` enum('Belum Dikerjakan','Sedang Dikerjakan','Selesai') NOT NULL DEFAULT 'Belum Dikerjakan',
  `tanggal_input` date NOT NULL,
  `gambar` varchar(100) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `tugas`
--

INSERT INTO `tugas` (`id_tugas`, `mata_kuliah`, `judul_tugas`, `deskripsi`, `deadline`, `status`, `tanggal_input`, `gambar`) VALUES
(1, 'Pemrograman Mobile', 'Aplikasi Manajemen Tugas', 'Membuat aplikasi CRUD menggunakan Flutter dan MySQL', '2026-02-05', 'Sedang Dikerjakan', '2026-01-15', '1769094593.jpeg'),
(2, 'Basis Data', 'Normalisasi Database', 'Menyusun database hingga bentuk normal ketiga', '2026-02-01', 'Belum Dikerjakan', '2026-01-14', '1769094739.jpeg'),
(3, 'Sistem Operasi', 'Resume Proses dan Thread', 'Membuat rangkuman materi proses dan thread', '2026-01-28', 'Selesai', '2026-01-10', '1769094653.jpeg'),
(4, 'Jaringan Komputer', 'Analisis Topologi Jaringan', 'Menganalisis kelebihan dan kekurangan topologi jaringan', '2026-02-03', 'Belum Dikerjakan', '2026-01-16', '1769094760.jpeg'),
(5, 'Rekayasa Perangkat Lunak', 'Dokumentasi Use Case', 'Menyusun use case diagram dan deskripsinya', '2026-02-07', 'Sedang Dikerjakan', '2026-01-17', '1769094774.png'),
(7, 'mobile teknologi', 'membuat project CRUD', 'adalah pokoknya', '2026-01-25', 'Belum Dikerjakan', '2026-01-22', '1769095584.png');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `tugas`
--
ALTER TABLE `tugas`
  ADD PRIMARY KEY (`id_tugas`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `tugas`
--
ALTER TABLE `tugas`
  MODIFY `id_tugas` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
