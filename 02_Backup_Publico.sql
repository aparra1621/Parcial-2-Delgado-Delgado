CREATE DATABASE  IF NOT EXISTS `delgado_delgado` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci */ /*!80016 DEFAULT ENCRYPTION='N' */;
USE `delgado_delgado`;
-- MySQL dump 10.13  Distrib 8.0.46, for Win64 (x86_64)
--
-- Host: 127.0.0.1    Database: delgado_delgado
-- ------------------------------------------------------
-- Server version	26.7.0

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- GTID state at the beginning of the backup 
--

--
-- Table structure for table `abogados`
--

DROP TABLE IF EXISTS `abogados`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `abogados` (
  `id_abogado` int NOT NULL AUTO_INCREMENT,
  `nombre` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `apellido` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `correo` varchar(150) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `telefono` varchar(20) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id_abogado`),
  UNIQUE KEY `correo` (`correo`)
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `abogados`
--

/*!40000 ALTER TABLE `abogados` DISABLE KEYS */;
INSERT INTO `abogados` VALUES (1,'Samuel','Jackson',NULL,NULL),(2,'Diane','Campbell',NULL,NULL),(3,'Harold','Gray',NULL,NULL),(4,'William','Harris',NULL,NULL),(5,'Keith','Lee',NULL,NULL),(6,'Ryan','Berry',NULL,NULL),(7,'Katherine','Green',NULL,NULL),(8,'Tiffany','Hawkins',NULL,NULL),(9,'Luis','Gonzalez',NULL,NULL);
/*!40000 ALTER TABLE `abogados` ENABLE KEYS */;

--
-- Table structure for table `aseguradoras`
--

DROP TABLE IF EXISTS `aseguradoras`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `aseguradoras` (
  `id_aseguradora` int NOT NULL AUTO_INCREMENT,
  `nombre` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id_aseguradora`),
  UNIQUE KEY `nombre` (`nombre`)
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `aseguradoras`
--

/*!40000 ALTER TABLE `aseguradoras` DISABLE KEYS */;
INSERT INTO `aseguradoras` VALUES (2,'ANCON'),(1,'ASSA'),(3,'CONANCE'),(9,'FEDPA'),(4,'INTEROCEANICA'),(6,'MAPFRE'),(5,'PARTICULAR'),(8,'SURA');
/*!40000 ALTER TABLE `aseguradoras` ENABLE KEYS */;

--
-- Table structure for table `expedientes`
--

DROP TABLE IF EXISTS `expedientes`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `expedientes` (
  `id_expediente` int NOT NULL AUTO_INCREMENT,
  `conductor` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `numero_caso` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `id_aseguradora` int NOT NULL,
  `id_tipo_caso` int NOT NULL,
  `id_abogado` int NOT NULL,
  `id_juzgado` int NOT NULL,
  `fecha_inicio` date NOT NULL,
  `fecha_finalizacion` date DEFAULT NULL,
  `formato` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `estado` enum('Pendiente','En curso','Cerrado') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Pendiente',
  PRIMARY KEY (`id_expediente`),
  UNIQUE KEY `numero_caso` (`numero_caso`),
  KEY `id_aseguradora` (`id_aseguradora`),
  KEY `id_tipo_caso` (`id_tipo_caso`),
  KEY `id_abogado` (`id_abogado`),
  KEY `id_juzgado` (`id_juzgado`),
  CONSTRAINT `expedientes_ibfk_1` FOREIGN KEY (`id_aseguradora`) REFERENCES `aseguradoras` (`id_aseguradora`),
  CONSTRAINT `expedientes_ibfk_2` FOREIGN KEY (`id_tipo_caso`) REFERENCES `tipos_caso` (`id_tipo_caso`),
  CONSTRAINT `expedientes_ibfk_3` FOREIGN KEY (`id_abogado`) REFERENCES `abogados` (`id_abogado`),
  CONSTRAINT `expedientes_ibfk_4` FOREIGN KEY (`id_juzgado`) REFERENCES `juzgados` (`id_juzgado`)
) ENGINE=InnoDB AUTO_INCREMENT=12 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `expedientes`
--

/*!40000 ALTER TABLE `expedientes` DISABLE KEYS */;
INSERT INTO `expedientes` VALUES (1,'Anthony Trejo','CAS-001',1,1,2,5,'2019-01-07',NULL,'FMT-001','Pendiente'),(2,'Angel Delgado','CAS-002',2,2,3,4,'2019-01-07',NULL,'FMT-002','En curso'),(3,'Ricardo De Alba','CAS-003',1,1,4,5,'2019-01-07',NULL,'FMT-003','Pendiente'),(4,'Martin Amado Martinez','CAS-004',1,2,5,1,'2017-03-09','2017-06-15','FMT-004','Cerrado'),(5,'Erick Vega','CAS-005',2,1,3,3,'2018-02-13',NULL,'FMT-005','En curso'),(6,'Melissa Diaz','CAS-006',3,2,2,2,'2018-11-02',NULL,'FMT-006','Pendiente'),(7,'Guillermo Ungo','CAS-007',2,1,4,6,'2019-07-12',NULL,'FMT-007','En curso'),(8,'Gilda De Goldner','CAS-008',1,2,2,7,'2019-01-07','2019-05-20','FMT-008','Cerrado'),(9,'Yolanda Mora De Valdes','CAS-009',1,1,3,2,'2019-02-09','2019-08-10','FMT-009','Cerrado'),(10,'Carlos Mendoza','CAS-010',1,1,2,3,'2026-12-08',NULL,'FMT-010','Pendiente'),(11,'Roberto Martinez','CAS-011',6,1,1,1,'2026-12-08',NULL,'FMT-011','En curso');
/*!40000 ALTER TABLE `expedientes` ENABLE KEYS */;

--
-- Table structure for table `juzgados`
--

DROP TABLE IF EXISTS `juzgados`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `juzgados` (
  `id_juzgado` int NOT NULL AUTO_INCREMENT,
  `nombre` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `ubicacion` varchar(150) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id_juzgado`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `juzgados`
--

/*!40000 ALTER TABLE `juzgados` DISABLE KEYS */;
INSERT INTO `juzgados` VALUES (1,'Juzgado 1ro','Pedregal'),(2,'Juzgado 2do','Pedregal'),(3,'Juzgado 3ro','Pedregal'),(4,'Juzgado 4to','Pedregal'),(5,'Juzgado 5to','Pedregal'),(6,'Alcaldia de Panama','Panama'),(7,'Juzgado de Chitre','Chitre'),(8,'juzgado 6to','Panama');
/*!40000 ALTER TABLE `juzgados` ENABLE KEYS */;

--
-- Table structure for table `tipos_caso`
--

DROP TABLE IF EXISTS `tipos_caso`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `tipos_caso` (
  `id_tipo_caso` int NOT NULL AUTO_INCREMENT,
  `nombre` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id_tipo_caso`),
  UNIQUE KEY `nombre` (`nombre`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `tipos_caso`
--

/*!40000 ALTER TABLE `tipos_caso` DISABLE KEYS */;
INSERT INTO `tipos_caso` VALUES (3,'civil'),(2,'Penal'),(1,'Transito');
/*!40000 ALTER TABLE `tipos_caso` ENABLE KEYS */;

--
-- Table structure for table `usuarios`
--

DROP TABLE IF EXISTS `usuarios`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `usuarios` (
  `id_usuario` int NOT NULL AUTO_INCREMENT,
  `usuario` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `contrasena` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `rol` enum('Administrador','Abogado') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Abogado',
  `id_abogado` int DEFAULT NULL,
  PRIMARY KEY (`id_usuario`),
  UNIQUE KEY `usuario` (`usuario`),
  UNIQUE KEY `id_abogado` (`id_abogado`),
  CONSTRAINT `usuarios_ibfk_1` FOREIGN KEY (`id_abogado`) REFERENCES `abogados` (`id_abogado`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `usuarios`
--

/*!40000 ALTER TABLE `usuarios` DISABLE KEYS */;
/*!40000 ALTER TABLE `usuarios` ENABLE KEYS */;
--
-- Temporary view structure for view `vw_expedientes_aseguradoras`
--

DROP TABLE IF EXISTS `vw_expedientes_aseguradoras`;
/*!50001 DROP VIEW IF EXISTS `vw_expedientes_aseguradoras`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_expedientes_aseguradoras` AS SELECT 
 1 AS `id_aseguradora`,
 1 AS `aseguradora`,
 1 AS `total_expedientes`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_expedientes_completos`
--

DROP TABLE IF EXISTS `vw_expedientes_completos`;
/*!50001 DROP VIEW IF EXISTS `vw_expedientes_completos`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_expedientes_completos` AS SELECT 
 1 AS `id_expediente`,
 1 AS `conductor`,
 1 AS `numero_caso`,
 1 AS `aseguradora`,
 1 AS `tipo_caso`,
 1 AS `abogado`,
 1 AS `juzgado`,
 1 AS `ubicacion`,
 1 AS `fecha_inicio`,
 1 AS `fecha_finalizacion`,
 1 AS `formato`,
 1 AS `estado`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_resumen_estados`
--

DROP TABLE IF EXISTS `vw_resumen_estados`;
/*!50001 DROP VIEW IF EXISTS `vw_resumen_estados`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_resumen_estados` AS SELECT 
 1 AS `total_expedientes`,
 1 AS `pendientes`,
 1 AS `en_curso`,
 1 AS `cerrados`*/;
SET character_set_client = @saved_cs_client;

--
-- Final view structure for view `vw_expedientes_aseguradoras`
--

/*!50001 DROP VIEW IF EXISTS `vw_expedientes_aseguradoras`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_expedientes_aseguradoras` AS select `a`.`id_aseguradora` AS `id_aseguradora`,`a`.`nombre` AS `aseguradora`,count(`e`.`id_expediente`) AS `total_expedientes` from (`aseguradoras` `a` left join `expedientes` `e` on((`a`.`id_aseguradora` = `e`.`id_aseguradora`))) group by `a`.`id_aseguradora`,`a`.`nombre` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_expedientes_completos`
--

/*!50001 DROP VIEW IF EXISTS `vw_expedientes_completos`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_expedientes_completos` AS select `e`.`id_expediente` AS `id_expediente`,`e`.`conductor` AS `conductor`,`e`.`numero_caso` AS `numero_caso`,`a`.`nombre` AS `aseguradora`,`t`.`nombre` AS `tipo_caso`,concat(`b`.`nombre`,' ',`b`.`apellido`) AS `abogado`,`j`.`nombre` AS `juzgado`,`j`.`ubicacion` AS `ubicacion`,`e`.`fecha_inicio` AS `fecha_inicio`,`e`.`fecha_finalizacion` AS `fecha_finalizacion`,`e`.`formato` AS `formato`,`e`.`estado` AS `estado` from ((((`expedientes` `e` join `aseguradoras` `a` on((`e`.`id_aseguradora` = `a`.`id_aseguradora`))) join `tipos_caso` `t` on((`e`.`id_tipo_caso` = `t`.`id_tipo_caso`))) join `abogados` `b` on((`e`.`id_abogado` = `b`.`id_abogado`))) join `juzgados` `j` on((`e`.`id_juzgado` = `j`.`id_juzgado`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_resumen_estados`
--

/*!50001 DROP VIEW IF EXISTS `vw_resumen_estados`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_resumen_estados` AS select count(0) AS `total_expedientes`,count((case when (`expedientes`.`estado` = 'Pendiente') then 1 end)) AS `pendientes`,count((case when (`expedientes`.`estado` = 'En curso') then 1 end)) AS `en_curso`,count((case when (`expedientes`.`estado` = 'Cerrado') then 1 end)) AS `cerrados` from `expedientes` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-08 17:45:38
