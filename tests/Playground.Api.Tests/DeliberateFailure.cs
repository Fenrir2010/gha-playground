namespace Playground.Api.Tests;

public class DeliberateFailure
{
    [Fact]
    public void Fails() => Assert.Fail("Deliberate failure to prove the build gate blocks merging");
}
