#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let who=names.join("、")
  let safe(k)=if blind{""}else{g(k)}
  let cw=(..latin-serif,..zh-serif)
  let ch=(..latin-serif,..zh-sans)
  let paper=(paper:"a4",margin:(top:23mm,bottom:26mm,left:30mm,right:23mm))
  let pb()=pagebreak(weak:true)
  let tx(c,size:12pt,font:cw,w:"regular")=text(c,font:font,size:size,weight:w)
  let title(c)=align(center,tx(c,size:16pt,font:ch,w:"bold"))
  let header(t)=align(center,tx(t,size:10.5pt))
  let foot(n)=context align(center,tx(counter(page).display(n),size:9pt))
  let field(c)=block(width:100%,stroke:(bottom:.5pt),inset:(bottom:3pt),align(center,tx(c,size:14pt)))
  set document(title:meta.title,author:names)
  set text(font:cw,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  page(..paper,header:none,footer:none,{
    set par(first-line-indent:0pt,leading:8pt,spacing:8pt,justify:false)
    v(21mm);align(center,image("wordmark.jpg",alt:"湖州学院校徽及中英文校名",width:116mm));v(24mm)
    align(center,tx([#g("graduation_year") 届本科毕业论文（设计）],size:23pt,w:"bold"));v(25mm)
    grid(columns:(41mm,1fr),column-gutter:3mm,row-gutter:13pt,align:left+bottom,
      [论　文　题　目：],field(tx(meta.title,size:16pt,w:"bold")),
      [论文题目（英文）：],field(tx(g("title_en"),size:16pt,font:latin-serif,w:"bold")),
      [学 生 姓 名：],grid(columns:(1fr,auto,1fr),align:left+bottom,field(who),[学　号：],field(safe("student_id"))),
      [专 业 名 称：],field(g("major")),
      [指 导 教 师：],grid(columns:(1fr,auto,1fr),align:left+bottom,field(safe("supervisor")),[职　称：],field(safe("supervisor_title"))),
      [所 在 学 院：],field(g("college")),[完 成 日 期：],field(if g("date")!=""{g("date")}else{[　　年　　月　　日]})
    )
  })
  if not blind{
    if g("declaration_pdf")!=""{oni-embed-pdf-pages(g("declaration_pdf"),pages:(1,))}
    else{page(..paper,header:none,footer:none,{
      title([湖州学院本科毕业论文（设计）诚信承诺书]);v(11mm)
      let pledge(c)=block(inset:5pt,width:100%,c)
      table(columns:(35mm,1fr,24mm,1fr),stroke:.55pt,inset:6pt,align:left+horizon,
        [毕业论文（设计）题目],table.cell(colspan:3,meta.title),
        [学生姓名],who,[年级],g("year"),[学号],g("student_id"),[所在学院],g("college"),
        [所学专业],table.cell(colspan:3,g("major")),
        [学生承诺],table.cell(colspan:3,pledge({
          [我承诺在毕业论文（设计）活动中遵守学校有关规定，恪守学术规范，在本人的毕业论文（设计）内容除特别注明和引用外，均为本人观点，不存在剽窃、抄袭他人的学术观点、思想和成果，不存在伪造、篡改实验数据。如有违规行为发生我愿承担一切责任，接受学校的处理，并承担相应的法律责任。]
          v(12mm);align(right,[学生（签名）：　　　年　月　日])
        })),
        [指导教师承诺],table.cell(colspan:3,pledge({
          [我承诺在指导学生毕业论文（设计）活动中遵守学校有关规定，恪守学术规范，经过本人认真核查，该同学的毕业论文（设计）内容除特别注明和引用外，均为该生本人观点，未发现剽窃、抄袭他人的学术观点、思想和成果，未发现伪造、篡改实验数据的现象。]
          v(12mm);align(right,[指导教师（签名）：　　　年　月　日])
        })))
    })}
  }
  let numbering-by-discipline=(a,..more)=>{
    let rest=more.pos()
    let n=rest.len()
    if n==0{numbering("一、",a)}
    else if g("discipline")=="science"{numbering("1.1.",a,..rest)}
    else if n==1{numbering("（一）",rest.last())}
    else if n==2{numbering("1.",rest.last())}
    else if n==3{numbering("（1）",rest.last())}
    else{numbering("1)",rest.last())}
  }
  set heading(numbering:numbering-by-discipline)
  show heading:h=>context{
    let d=h.depth
    let seq=if h.numbering==none{[]}else{numbering(h.numbering,..counter(heading).at(h.location()))}
    set par(first-line-indent:0pt,leading:8pt,spacing:8pt,justify:false)
    block(sticky:true,width:100%,above:if d==1{14pt}else{7pt},below:if d==1{16pt}else{6pt},
      align(if d==1{center}else{left},tx([#seq#h.body],size:if d==1{16pt}else if d==2{14pt}else{12pt},font:ch,w:"bold")))
  }
  let parts(c)=if c.func()==[].func(){c.children}else{(c,)}
  if parts(s("body")).any(x=>x.func()==heading and x.depth==1) or has("introduction"){
    set page(..paper,header:header([目录]),footer:none,numbering:none)
    title([目　　录]);v(17pt)
    show outline.entry:set par(first-line-indent:0pt,leading:12pt,spacing:12pt)
    outline(title:none,depth:if g("toc_depth")=="three"{3}else{2},indent:1.35em)
  }
  if has("abstract") or has("abstract-en"){
    set page(..paper,header:header([摘要]),footer:foot("I"),numbering:"I")
    counter(page).update(1)
    if has("abstract"){
      show heading.where(body:[中文摘要]): _=>title([摘　　要])
      heading([中文摘要],numbering:none);v(16pt);s("abstract")
      if meta.keywords_list.len()>0{parbreak();v(18pt);[#tx([关键词：],font:ch,w:"bold")#meta.keywords_list.join("；")]}
      pb()
    }
    if has("abstract-en"){
      set text(font:(..latin-serif,..zh-serif),size:14pt,lang:"en")
      set par(first-line-indent:(amount:2em,all:true),leading:9pt,spacing:9pt)
      heading([ABSTRACT],numbering:none);v(16pt);s("abstract-en")
      if meta.keywords_en_list.len()>0{parbreak();v(18pt);[#strong[Key Words: ]#meta.keywords_en_list.join("; ")]}
    }
  }
  pb()
  set page(..paper,header:header([湖州学院本科毕业论文（设计）]),numbering:"1",footer:foot("1"))
  counter(page).update(1)
  if has("introduction"){let slot-nodes=if s("introduction").has("children"){s("introduction").children}else{(s("introduction"),)}
    let slot-has-title=slot-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if not slot-has-title{heading([绪　　论])};s("introduction")}
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  s("body")
  if has("bibliography"){
    pb();heading([参考文献],numbering:none)
    render-bib(s("bibliography"),size:10.5pt,leading:7pt,entry-spacing:7pt)
  }
  if has("appendix"){
    pb();counter(heading).update(0)
    let xs=parts(s("appendix"))
    let k=xs.position(x=>x.func()==heading and x.depth==1)
    let prefix=if k!=none and k>0{xs.slice(0,k)}else{()}
    let anchor=prefix.last(default:none)
    let anchored=anchor!=none and anchor.func()==(context {}).func()
    if k==none{heading([附　　录],numbering:none)}
    show heading.where(level:1):h=>{pb();h}
    set heading(numbering:(a,..m)=>if m.pos().len()==0{[附录#box(width:1em)#numbering("A",a)#box(width:1em)]}else{numbering("A.1",a,..m)})
    if k==none{xs.join()}else{if anchored{anchor};xs.at(k);(if anchored{prefix.slice(0,-1)}else{prefix}).join();xs.slice(k+1).join()}
  }
  if not blind and has("acknowledgements"){pb();heading([后　　记],numbering:none);s("acknowledgements")}
  if not blind and g("back_cover_pdf")!=""{oni-embed-pdf-pages(g("back_cover_pdf"),pages:(1,))}
}
