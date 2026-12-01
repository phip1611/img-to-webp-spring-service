# Builds the maven project.

{
  lib,
  maven,
  testDeps,
  runtimeDeps,
}:

let
  pname = "img-to-webp-service";
in
maven.buildMavenPackage {
  inherit pname;
  name = "${pname}-maven-project";
  version = "4.0.0-SNAPSHOT";
  src = lib.sourceByRegex ../. [
    "^img-to-webp-service.*"
    "^img-to-webp-lib.*"
    "pom.xml"
  ];

  # The mavenFetch step, an hidden intermediate step of buildMavenPackage, can only fetch
  # the test dependencies when it also executes the tests. This is a limitation of maven.
  # Hence, the fetch step also executes the tests. I  can either skip all tests or run the
  # tests also in the fetch step.
  mvnFetchExtraArgs = {
    nativeBuildInputs = [ maven ] ++ testDeps;
  };

  # Hash of Maven dependencies.
  # mvnHash = lib.fakeHash;
  mvnHash = "sha256-vYeidneFCmXW04FoBmf3gLARMgEi92AbJyNd2kRUBUE=";

  nativeBuildInputs = runtimeDeps;

  installPhase = ''
    runHook preInstall

    mkdir $out

    # Copy "a/target" and "b/target" to $out
    find . -type d -name target | xargs -I {} cp --parents -r {} $out

    runHook postInstall
  '';
}
