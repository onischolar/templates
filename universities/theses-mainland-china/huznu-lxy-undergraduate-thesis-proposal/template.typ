#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let black=zh-sans
  let cn=latin-serif+zh-serif
  let blind=meta.is_blind
  let get(k)=meta.at(k,default:"")
  let private(k)=if blind {""} else {get(k)}
  let names=if blind {()} else {meta.authors.map(a=>a.name)}
  let slot(k)=slots.at(k,default:[])
  let en=if get("en_title")=="" {meta.at("title_en",default:"")} else {get("en_title")}
  let title=[毕业论文(设计)开题报告]
  let paper=(paper:"a4",margin:(x:90pt,y:72pt),header:none,footer:none)
  set page(..paper)
  set document(title:meta.title,author:names)
  set text(font:cn,lang:"zh",size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:7.5pt,spacing:7.5pt,first-line-indent:(amount:2em,all:true),justify:true)
  let center-label(c,s)=align(center,text(font:black,weight:"bold",size:s,c))
  page(..paper,{
    set par(leading:4pt,spacing:4pt,first-line-indent:0pt,justify:false)
    v(43.85pt)
    align(center,image("wordmark.png",alt:"湖州师范大学校徽及校名",width:356.35pt))
    v(95pt)
    center-label(title,30pt)
    let mark(c)=text(font:black,size:16pt,weight:"bold",c)
    let form=pad(left:35pt,grid(columns:(146pt,1fr),row-gutter:26pt,align:(left+horizon),
      mark([课 题 名 称：]), text(size:14pt,meta.title),
      mark([课题名称（英文）：]), text(size:14pt,en),
      mark([学 生 姓 名：]), grid(columns:(1fr,auto,1fr),column-gutter:4pt,align:horizon,
        text(size:12pt,names.join("、")),mark([学号：]),text(size:12pt,private("student_id"))),
      mark([专 业 名 称：]), text(size:14pt,get("major")),
      mark([指 导 教 师：]), grid(columns:(1fr,auto,.7fr),column-gutter:4pt,align:horizon,
        text(size:12pt,private("advisor")),mark([职称：]),text(size:12pt,private("advisor_rank"))),
      mark([所 在 学 院：]), text(size:14pt,[理学院])))
    context {
      let excess=calc.max(0pt,measure(form,width:415pt).height - 230pt)
      v(calc.max(78pt,155pt - excess))
    }
    form
    v(1fr)
    center-label([教务处制表],16pt)
  })
  page(..paper,{
    set text(font:black,size:12pt,weight:"regular",lang:"zh",top-edge:1em,bottom-edge:0pt)
    set par(leading:4pt,spacing:15.6pt,first-line-indent:(amount:2em,all:true),justify:false)
    v(215pt)
    center-label([说　明],18pt)
    v(19pt)
    par([1．依学校本科毕业论文（设计）管理办法，学生须先完成开题报告，经导师签注、教研室审查及系主任批准后实施。])
    par([2．开题报告用于本科毕业论文（设计）的答辩资格审查，应在前期完成。报告不合格的学生不进入答辩。])
    par([3．各项逐条如实填写，文字应明确、严谨。外来语请同时给出原文和中文，缩写首次出现时请写出全称。])
    par([4．学生本人对课题及研究工作的分析和描述不得少于2000字，应体现整理归纳和个人见解，不得拼凑网络材料。])
    par([5．各系在开题检查结束后，另行汇总并撰写开题情况报告。])
  })
  let frame(body)=block(width:100%,stroke:.5pt,inset:(x:4pt,y:7pt),above:0pt,below:0pt,breakable:true,body)
  let head(c)=block(width:100%,sticky:true,above:0pt,below:5pt,text(font:black,size:12pt,c))
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()==1{[#n.first().]}else{numbering("1.1",..n)}
  })
  show heading: hd=>context {
    let n=if hd.numbering==none{[]}else{[#numbering(hd.numbering,..counter(heading).at(hd.location()))#h(.5em)]}
    head(n + hd.body)
  }
  show figure.where(kind:image): f=>context {
    if f.placement==none {set block(above:9pt, below:9pt);f}
    else{set place(clearance:calc.max(9pt,place.clearance.to-absolute()));f}
  }
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(above:9pt,below:9pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt)
  let checkbox(c,key,val)=box([#box(width:7pt,height:7pt,stroke:.5pt,align(center+horizon,if get(key)==val{text(size:7pt)[√]}else{[]})) #c])
  let label-text(c)=align(center,text(font:black,c))
  v(212pt)
  center-label(title,18pt)
  v(26pt)
  pad(left:-5pt,right:-8pt,{
    set par(leading:4pt,spacing:4pt,first-line-indent:0pt,justify:false)
    table(columns:(78pt,74pt,50pt,79pt,71pt,1fr),stroke:.5pt,inset:(x:3pt,y:6.75pt),align:left+horizon,
      label-text([学生姓名]),text(size:10pt,names.join("、")),label-text([学号]),private("student_id"),label-text([专业]),get("major"),
      label-text([指导教师]),private("advisor"),label-text([职称]),private("advisor_rank"),label-text([所在学院]),[理学院],
      label-text([课题来源]),table.cell(colspan:5,align:center+horizon,
        [#checkbox([理论研究],"project_source","theory")　#checkbox([应用研究],"project_source","applied")　#checkbox([设计开发],"project_source","development")　#checkbox([其他],"project_source","other")]),
      label-text([课题类型]),table.cell(colspan:5,align:center+horizon,
        [#checkbox([教师命题],"project_type","teacher")　　#checkbox([学生自主命题],"project_type","student")　　#checkbox([教师科研课题],"project_type","research")]),
      label-text([课题名称]),table.cell(colspan:5,meta.title),
    )
    set par(leading:7.5pt,spacing:7.5pt,first-line-indent:(amount:2em,all:true),justify:true)
    let section(n,heading-text,k)=frame({
      counter(heading).update((n,))
      head(heading-text)
      slot(k)
    })
    section(1,[一、选题依据及意义 #text(size:10.5pt)[（不少于300字）]],"body")
    section(2,[二、研究目标与主要内容 #text(size:10.5pt)[（含论文(设计)提纲，不少于300字）]],"objectives")
    section(3,[三、研究方法和手段],"methods")
    section(4,[四、文献综述 #text(size:10.5pt)[（在对选题涉及的研究领域的文献进行广泛阅读或调查的基础上，对该领域的研究现状、发展动态等内容进行综述，并提出自己的见解和研究思路。不少于500字）]],"literature-review")
    frame({
      head([五、参考文献 #text(size:9pt)[（作者、书名或论文（设计）题目、出版社或刊号、出版年月或出版期号）]])
      if (slots.at("bibliography", default: none) not in (none, [], [ ])) {render-bib(slots.bibliography,size:10.5pt,leading:7.5pt,entry-spacing:7.5pt)}
    })
    section(6,[六、特色与创新],"innovation")
    section(7,[七、工作进度安排（时间、内容、步骤）],"schedule")
    if not blind {
      block(width:100%,breakable:false,above:0pt,below:0pt,{
        set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
        table(columns:(78pt,175pt,1fr),stroke:.5pt,inset:6pt,
         align:left+horizon,
         [指导教师意见],table.cell(colspan:2,align:right+bottom,
           [#v(22pt)指导教师签名：　　　　 #linebreak()年　月　日]),
         table.cell(colspan:2,align:center)[教研室意见],table.cell(align:center)[学院意见],
         table.cell(colspan:2,align:right+bottom)[#v(25pt)主任签名：　　　 #linebreak()年　月　日],
         table.cell(align:right+bottom)[#v(25pt)教学院长签名：　　#linebreak()年　月　日],
        )
      })
    }
  })
}
