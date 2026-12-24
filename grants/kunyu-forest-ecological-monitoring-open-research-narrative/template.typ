#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let blind=meta.at("is_blind",default:false)
  let people=if blind {()} else {meta.at("authors",default:())}
  let title=meta.at("project_title",default:"")
  set document(title:if title!="" {title} else {meta.at("title",default:"")},author:())
  set page(paper:"a4",margin:(left:73.7pt,right:73.7pt,top:69.15pt,bottom:84.0pt),
    background:context place(top+left,dx:282.65pt,dy:770.1pt,box(width:30pt,align(center,text(font:latin-serif,size:9pt,top-edge:9pt,bottom-edge:0pt,str(counter(page).get().first()))))))
  set text(font:zh-serif,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt,overhang:false)
  set par(leading:11.4pt,spacing:11.4pt,first-line-indent:(amount:24pt,all:true),justify:true)
  let black=latin-serif.slice(0,2)+zh-sans
  show heading:set text(font:black,size:14pt,top-edge:14pt)
  show heading:set block(sticky:true)
  set heading(numbering:none)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none {set block(above:gap, below:gap);it}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  let a2=[（研究意义、国内外研究现状及发展动态分析、科学意义及其应用前景。附主要参考文献目录，不多于 2000 字）]
  let a9=[（团队成员情况，列明团队负责人、团队成员，团队任务分工等情况）]
  let sub1=[（一）研究基础（与本课题相关的研究工作积累和已取得的研究工作成绩）；]
  let sub2=[（二）工作条件（包括已具备的实验条件，尚缺少的实验条件和拟解决的途径）；]
  let h(t,note:[])=block(width:100%,above:0pt,below:0pt,sticky:true,
    par(first-line-indent:0pt,leading:24.95pt,spacing:24.95pt,justify:false)[
      #text(size:15pt,top-edge:15pt,weight:"bold",t)#text(size:14pt,top-edge:14pt,note)])
  let sub(t)=block(width:100%,above:0pt,below:0pt,sticky:true,
    text(size:14pt,top-edge:14pt,par(first-line-indent:(amount:21.1pt,all:true),leading:24.6pt,spacing:24.6pt,justify:false,t)))
  let has(x)=x not in (none,"",[],[ ])
  let sections=(
    ([三、研究目标],"objectives",92.3pt),
    ([四、研究内容与方案],"research-plan",92.3pt),
    ([五、拟解决的关键科学问题],"scientific-questions",103.9pt),
    ([六、考核指标],"indicators",103.8pt),
    ([七、进度安排],"timeline",0pt),
  )
  let widths=(51.8pt,22.3pt,22.3pt,61.5pt,51.9pt,94.4pt,38.1pt,47.5pt,58.1pt)
  let get-person(a,k)={
    let x=a.at(k,default:"")
    if x==none {""} else {str(x)}
  }
  let real(i,a,f,k)= {
    let typed=meta.at("team"+str(i)+"_"+f,default:"")
    if typed!="" {typed} else {get-person(a,k)}
  }
  let row(i,a)=(
    get-person(a,"name"),
    get-person(a,"gender"),
    get-person(a,"age"),
    get-person(a,"position"),
    get-person(a,"discipline"),
    a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(v=>v!="").dedup().join("；"),
    real(i,a,"task","project_task"),
    real(i,a,"months","person_months"),
    "",
  )
  let body-keys=("body","objectives","research-plan","scientific-questions","indicators","timeline","research-foundation","facilities")
  let has-bib=(slots.at("bibliography", default: none) not in (none, [], [ ]))
  let any-content=body-keys.any(k=>has(s(k))) or has-bib
  v(7.1pt)
  h([二、立项依据],note:a2)
  if any-content {
    if has(s("body")) {v(8pt);s("body")}
    if has-bib {v(8pt);render-bib(s("bibliography"))}
    v(13pt)
  } else {v(123.3pt)}
  for (t,k,empty-gap) in sections {
    h(t)
    if any-content {
      if has(s(k)) {v(8pt);s(k)}
      v(13pt)
    } else {v(empty-gap)}
  }
  if not any-content {pagebreak(weak:true);v(48.45pt)}
  h([八、研究基础与工作条件])
  v(if any-content {12pt} else {25.9pt})
  sub(sub1)
  if any-content and has(s("research-foundation")) {v(8pt);s("research-foundation")}
  v(if any-content {13pt} else {48.7pt})
  sub(sub2)
  if any-content and has(s("facilities")) {v(8pt);s("facilities")}
  v(if any-content {13pt} else {47.1pt})
  h([九、研究团队],note:a9)
  v(if any-content {10pt} else {18.5pt})
  let blanks=("", "", "", "", "", "", "", "", "")
  let project=if people.len() > 0 {row(1,people.first())} else {blanks}
  let collaborators=if people.len() > 1 {people.slice(1).enumerate().map(((i,a))=>row(i+2,a))} else {()}
  let team=collaborators+range(calc.max(0,9 - collaborators.len())).map(_=>blanks)
  context {
    let fonts=(12pt,12pt,12pt,12pt,12pt,12pt,12pt,10.5pt,12pt)
    let metrics(vals)=vals.zip(widths.zip(fonts)).map(((x,(w,z)))=>{
      let real=if x==none {""} else {x}
      measure(block(width:w - 8pt,par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt,text(size:z,top-edge:z,real)))).height + 10pt
    }).fold(25.85pt,calc.max)
    let lead=metrics(project)
    let rest=team.map(metrics)
    set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
    table(columns:widths,rows:(31.15pt,116.3pt,lead,30.4pt)+rest,stroke:.5pt,
      align:center+horizon,inset:(x:4pt,top:2.5pt,bottom:6pt),
      table.cell(colspan:9,align:left+horizon,inset:(x:5.5pt,top:2.5pt,bottom:6pt))[项目负责人],
      [姓　名],[性#linebreak()别],[年#linebreak()龄],[职务/职#linebreak()称],[专　业],[所在单位],[责任#linebreak()分工],
      text(size:10.5pt,top-edge:10.5pt,par(leading:8.8pt,spacing:8.8pt)[投入本#linebreak()课题的#linebreak()全时工#linebreak()作时间#linebreak()（人#linebreak()月）]),
      [本人签#linebreak()名],..project,
      table.cell(colspan:9,align:left+horizon,inset:(x:5.5pt,top:2.5pt,bottom:6pt))[主要研究人员],
      ..team.flatten(),
    )
  }
}
