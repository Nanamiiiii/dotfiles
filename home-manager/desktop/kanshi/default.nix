{
  kanshiSettings ? [ ],
}:
{
  services.kanshi = {
    enable = true;
    settings = kanshiSettings;
  };
}
