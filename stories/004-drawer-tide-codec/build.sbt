ThisBuild / scalaVersion := "2.13.14"
ThisBuild / organization := "workshop.tide"
ThisBuild / version := "0.1.0-SNAPSHOT"

lazy val root = (project in file("."))
  .settings(
    name := "drawer-tide-codec",
    Compile / scalaSource := baseDirectory.value / "codec",
    Compile / mainClass := Some("drawertide.TideApp")
  )
