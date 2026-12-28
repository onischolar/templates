#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let a=meta.at("project_type",default:"other")=="youth-a"
  let blind=meta.at("is_blind",default:false)
  set document(title:meta.at("title",default:""),author:())
  let heading-strip= context {
    place(top+left,dx:78.8pt,dy:46.8pt,text(font:latin-serif,size:9pt,top-edge:9pt,bottom-edge:0pt,"ZJNSF"))
    place(top+left,dx:167.3pt,dy:45.3pt,text(font:zh-fangsong,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt,"浙江省自然科学基金项目申请书(2027 年度)"))
    place(top+left,dx:457.4pt,dy:46.8pt,text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt,[第#counter(page).display("1")页]))
    place(top+left,dx:65.2pt,dy:60.5pt,line(length:464.95pt,stroke:.75pt))
  }
  set page(paper:"a4",margin:(left:65.2pt,right:65.2pt,top:72pt,bottom:72pt),background:heading-strip)
  set text(font:zh-fangsong,size:14pt,lang:"zh",top-edge:14pt,bottom-edge:0pt,overhang:false)
  set par(first-line-indent:21.1pt,leading:13pt,spacing:13pt,justify:false)
  set heading(numbering:none)
  show std.heading: set text(size:14pt)
  show heading:set block(sticky:true)
  show raw.where(block:true):oni-raw-block
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none {block(above:gap,below:gap,it)}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  let v0(k)=slots.at(k,default:[])
  let objectives="本项目研究目标，以及与申请者研究工作长期目标的关系"
  let science="研究工作的科学意义与拟解决的关键科学问题"
  let design="项目研究内容，研究方案和进度安排"
  let novel="项目创新之处"
  let expected="预期研究结果"
  let label(number,title,sub:false)=block(width:100%,sticky:true,above:0pt,below:13pt,{
    set par(first-line-indent:0pt,leading:13pt,spacing:13pt)
    par([#h(if sub {42.1pt} else {21.1pt})#number#if sub {[ ]}#title])
  })
  let field(number,title,data,sub:false)={
    label(number,title,sub:sub)
    context {
      if data != "" and data != [] and measure(block(width:464pt,data)).height > 0.1pt {block(width:100%,above:0pt,below:13pt,data)}
    }
  }
  v(54.6pt)
  block(width:100%,above:0pt,below:0pt,align(center,text(font:zh-serif,size:22pt,weight:"bold",top-edge:22pt)[2027 年度浙江省自然科学基金]))
  v(6pt)
  block(width:100%,above:0pt,below:0pt,align(center,text(font:zh-serif,size:22pt,weight:"bold",top-edge:22pt)[项目申请书正文撰写提纲]))
  v(39.3pt)
  block(width:100%,above:0pt,below:13pt,{
    h(21.1pt)
    text(font:latin-serif.slice(0,2)+zh-sans,
      if a {"一、浙江省青A 项目及其延续项目申请书正文撰写提纲"}
      else {"二、其他浙江省自然科学基金项目申请书正文撰写提纲"})
  })
  field("1．","项目名称",meta.at("title",default:""))
  if a {
    field("2．","申请者本人主要学术成绩及其影响",if blind {[]} else {v0("achievements")})
    field("3．","申请者发表的主要论文论著（不超过 5 篇）、主要获奖成果（不超过 5 项）目录",if blind {[]} else {v0("representative-works")})
    label("4．","拟开展研究工作的报告")
    field("4.1",science,{v0("scientific-value"); if v0("scientific-value")!=[] {parbreak()}; v0("body")},sub:true)
    field("4.2",objectives,v0("research-objectives"),sub:true)
    field("4.3",design,v0("research-design"),sub:true)
    field("4.4",novel,v0("innovation"),sub:true)
    field("4.5","工作条件",v0("research-basis"),sub:true)
    field("4.6",expected,v0("outcomes"),sub:true)
    label("5．","参考文献")
  } else {
    field("2．",science,{v0("scientific-value"); if v0("scientific-value")!=[] {parbreak()}; v0("body")})
    field("3．",objectives,v0("research-objectives"))
    field("4．",design,v0("research-design"))
    field("5．",novel,v0("innovation"))
    field("6．","工作基础与工作条件",v0("research-basis"))
    field("7．",expected,v0("outcomes"))
    label("8．","参考文献")
  }
  render-bib(v0("bibliography"))
  if (not a and not blind) and ("achievements","representative-works",).any(k=>slots.at(k,default:none) not in (none, "", [], [ ], ())) {
    let lang=meta.at("lang",default:"en")
    let notice=if lang in ("zh-TW","zh-HK","zh-Hant") { "本人學術成績和代表性成果屬於青A及其延續專案，請選擇該專案型別檢視。" }
      else if meta.at("lang_code",default:"en")=="zh" { "本人学术成绩和代表性成果属于青A及其延续项目，请选择该项目类型查看。" }
      else { "Academic achievements and representative works belong to Youth A and continuation applications. Select that project type to review them." }
    block(width:100%,above:5pt,inset:5pt,stroke:.5pt,text(notice))
  }
}
