#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let prof=g("professional")==true
  let face=latin-serif+zh-serif
  let sheet=(paper:"a4",margin:(x:31.7mm,y:25.4mm))
  let new()=pagebreak(weak:true)
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let level-one(x)=x.func()==heading and x.depth==1
  let cen(c,s:18pt,font:face,w:"bold")=align(center,block({
    set par(first-line-indent:0pt,justify:false,leading:5pt)
    text(c,font:font,size:s,weight:w)
  }))
  let linefield(c)=block(width:100%,stroke:(bottom:.5pt),inset:(top:3pt,bottom:3pt),c)
  let rows(x,columns:(34mm,1fr),size:15pt,gap:6pt)={
    set text(size:size,font:face)
    set par(first-line-indent:0pt,leading:4pt,justify:false)
    grid(columns:columns,column-gutter:7pt,row-gutter:gap,align:left+horizon,
      ..x.map(((k,v))=>(strong(k),linefield(v))).flatten())
  }
  let composed(c)=page(..sheet,numbering:none,header:none,footer:none,
    background:place(bottom+center,image("ecupl-background.jpeg",width:210mm,height:134.4mm,fit:"stretch",alt:"East China University of Political Science and Law cover background")),c)
  let foot(n)=context cen(counter(page).display(n),s:9pt,w:"regular")
  let header=context {
    let front=query(<ecupl-front>).at(0,default:none)
    let physical=here().page()
    if front!=none{
      let odd=calc.odd(physical - front.location().page() + 1)
      cen(if odd{meta.title}else{[Thesis Submitted for the Master’s Degree, ECUPL]},s:10.5pt,w:"regular")
      v(1pt);line(length:100%,stroke:.5pt)
    }
  }
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(lang:"en",font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:0pt,justify:true)
  composed({
    align(right,block(width:76mm,rows((("Institution Code:","10276"),("Student ID:",if blind{""}else{g("student_id")})),columns:(37mm,1fr),size:12pt)))
    v(6mm);align(center,image("ecupl-wordmark.png",width:130mm,alt:"East China University of Political Science and Law"))
    v(1fr)
    cen([申请硕士学位论文],s:30pt,font:zh-sans+latin-serif,w:"regular")
    v(7pt);cen([Thesis Submitted for the Master’s Degree],s:20pt,w:"regular")
    v(6pt);cen(if prof{[(Professional Degree)]}else{[(Academic Degree)]},s:20pt,w:"regular")
    v(.6fr)
    set par(first-line-indent:0pt,justify:false)
    text([Title of the Thesis:],size:16pt,weight:"bold")
    linefield(cen(meta.title,s:18pt))
    v(.6fr)
    let fixed=if prof{(("Form of the Thesis",g("thesis_form")),)}else{()}
    let fill=(("Faculty",if blind{""}else{g("school")}),("Major",g("major")),("Research Area",g("research")),
      ("Cultivation Mode",g("cultivation")),("Supervisor",if blind{""}else{g("advisor")}),("Delivered Date",g("submission_date")))
    align(center,block(width:126mm,rows(fixed+fill,columns:(49mm,1fr))))
  })
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let source-body=nodes(slots.body)
  let abstract-fields(cn)={
    let k=if cn{("专　业","研究方向","作者姓名","指导教师")}else{("Major","Research Area","Author","Supervisor")}
    let a=if cn{(g("major_zh"),g("research_zh"),names.join("、"),g("advisor_zh"))}else{(g("major"),g("research"),names.join(", "),g("advisor"))}
    let pairs=k.zip(a).filter(((key,val))=>not blind or key not in ("作者姓名","指导教师","Author","Supervisor"))
    align(center,block(width:91mm,rows(pairs,columns:(30mm,1fr),size:12pt,gap:4pt)))
  }
  set page(..sheet,header:header,header-ascent:10.4mm,footer:foot("I"),footer-descent:7.9mm,numbering:none)
  counter(page).update(1);[#metadata(none)<ecupl-front>]
  if "abstract-en" in slots{
    cen(g("title_zh"),font:zh-sans+face)
    v(7pt);cen([摘要],s:14pt,font:zh-sans+face,w:"regular");v(12pt)
    abstract-fields(true);v(16pt)
    {set text(lang:"zh");slots.abstract}
    if meta.keywords_list.len()>0{v(12pt);par([\[关键词\]#meta.keywords_list.join("；")])}
    new()
  }
  if "abstract" in slots{
    cen(meta.title);v(7pt);cen([Abstract],s:14pt,w:"regular");v(12pt)
    abstract-fields(false);v(16pt)
    if "abstract-en" in slots{slots.at("abstract-en")}else{slots.abstract}
    let kw=if "abstract-en" in slots{meta.keywords_en_list}else{meta.keywords_list}
    if kw.len()>0{v(12pt);par([Key Words: #kw.join("; ")])}
    new()
  }
  let section(title,body,outlined:true)={new();heading(title,outlined:outlined,numbering:none);body}
  let number(..xs)={
    let a=xs.pos()
    if a.len()==1{[Chapter #a.first()]}else{numbering("1.1",..a)}
  }
  set heading(numbering:number)
  show heading:it=>{
    let l=it.level
    set text(font:face,weight:"bold",size:(18pt,15pt,14pt,12pt).at(l - 1,default:12pt))
    set par(first-line-indent:0pt,leading:5pt,justify:false)
    align(if l==1{center}else{left},block(above:if l==1{15pt}else{8pt},
      below:if l==1{18pt}else{9pt},inset:(left:if l>=3{1.5em}else{0pt}),sticky:true,it))
  }
  if source-body.any(level-one){
    show outline.entry:it=>{
      set text(font:face,size:if it.level==1{14pt}else{12pt})
      set par(first-line-indent:0pt,leading:6pt,spacing:0pt,justify:false)
      block(above:0pt,below:0pt,it)
    }
    section([Contents],outline(title:none,indent:12pt,depth:3),outlined:false)
    if g("catalogs")==true{
      section([List of Figures],outline(title:none,target:figure.where(kind:image)),outlined:false)
      section([List of Tables],outline(title:none,target:figure.where(kind:table)),outlined:false)
    }
  }
  new();set page(footer:foot("1"))
  counter(page).update(1)
  set footnote(numbering:i=>{
    let ns=query(footnote)
    let n=ns.at(i - 1,default:none)
    if n==none{"1"}else{str(ns.slice(0,i).filter(x=>x.location().page()==n.location().page()).len())}
  })
  show footnote.entry:set text(font:face,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,spacing:0pt,leading:2pt,justify:true)
  set footnote.entry(indent:0pt,gap:1em)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,justify:false)
  show figure.caption:set align(center)
  show figure.where(kind:table):set figure.caption(position:top)
  set table(align:center+horizon,stroke:none,inset:(x:3pt,y:4pt))
  show table:set par(first-line-indent:0pt,leading:3pt,justify:false)
  show figure.where(kind:table):f=>context{
    let t=f.body.fields().at("children",default:(f.body,)).first();let h=t.fields().at("children",default:()).first(default:none)
    if h!=none and h.func()==table.header and not t.children.any(x=>x.func()==table.hline){
      let cols=t.columns.len();let rows=1+calc.ceil((t.children.len()-1)/cols)
      set table(stroke:(_,y)=>(top:if y==0{1pt}else{none},bottom:if y==0{.5pt}else if y==rows - 1{1pt}else{none}))
      show table.cell: cell=>block(width:146.6mm/cols,above:0pt,below:0pt,cell)
      f
    }else{f}
  }
  set math.equation(number-align:right)
  let close-note(xs)={
    let queue=()
    let out=()
    for x in xs{
      if x.func()==footnote{queue.push(x)}
      else if queue.len()>0 and x.func()==text{
        let m=x.text.match(regex("^[.,;:!?。，；：！？]+"))
        if m!=none{
          while out.len()>0 and out.last().func()==[ ].func(){let _=out.pop()}
          if out.len()>0 and out.last().func()==text{
            let last=out.pop()
            out.push(text(last.text.replace(regex("[ \t]+$"),"")))
          }
          out+=(text(m.text),)+queue+(text(x.text.slice(m.text.len())),)
        }else{out+=queue+(x,)}
        queue=()
      }else{out+=queue+(x,);queue=()}
    }
    out+queue
  }
  let chapter-body(xs,appendix:false)={
    let n=0
    let standalone=false
    let rehead(x,c)={
      let k=x.at("label",default:none)
      let y=heading(c,depth:x.depth,numbering:none)
      if k==none{y}else{[#y#k]}
    }
    for x in close-note(xs){
      if level-one(x){
        new()
        let title=if x.body.func()==text{x.body.text}else{""}
        standalone=not appendix and title in ("Introduction","Preface","Foreword","Conclusion","Concluding Remark","Concluding Remarks")
        if not standalone{n+=1}
        if appendix{
          rehead(x,[Appendix #numbering("A",n) #x.body]);counter(heading).update((n,0))
        }else if standalone{rehead(x,x.body)}else{x}
        counter(math.equation).update(0)
      }else{
        let f=if appendix{numbering("A",calc.max(1,n))}else{str(calc.max(1,n))}
        set math.equation(numbering:i=>[(#f.#i)])
        if standalone and x.func()==heading{rehead(x,x.body)}else if appendix{
          set heading(numbering:"1.1")
          x
        }else{x}
      }
    }
  }
  chapter-body(source-body)
  if slots.bibliography!=none and slots.bibliography!=[]{
    section([References],render-bib(slots.bibliography,size:12pt,leading:6pt,entry-spacing:0pt))
  }
  if "appendix" in slots{
    let xs=nodes(slots.appendix)
    if xs.any(level-one){let k=xs.position(level-one);let prefix=xs.slice(0,k);
let mark=prefix.enumerate().filter(((_,x))=>x.func()==(context []).func()).map(x=>x.first()).last(default:none);
let anchor=if mark==none{()}else{(prefix.at(mark),)};let intro=if mark==none{prefix}else{prefix.slice(0,mark)+prefix.slice(mark+1)};
chapter-body(anchor+(xs.at(k),)+intro+xs.slice(k+1),appendix:true)}else{section([Appendix],slots.appendix)}
  }
  if not blind and "publications" in slots{section([Research Results Obtained During the Study for Master Degree],slots.publications)}
  if not blind and "acknowledgements" in slots{section([Acknowledgements],slots.acknowledgements)}
  new();set page(footer:none)
  if not blind and g("statement_pdf")!=""{oni-embed-pdf-pages(g("statement_pdf"),pages:(1,))}
  else{
    set par(spacing:0pt)
    if not blind{align(right,[Student ID: #g("student_id")])}
    v(14pt);cen([Statement of Originality]);v(17pt)
    [This thesis (Titled as #emph(meta.title)) is my personal research achievements under the guidance of my supervisor. The thesis does not include research results that have been published or written by other individuals or institutions, except for special annotations and acknowledgments are made in the thesis. The author had made clear statements and expressed gratitude for the inspiration and contributions to this thesis of other researchers.]
    if not blind{
      v(12pt);par([Faculty: #g("school")　 Major: #g("major")]);v(8pt)
      par([Signature of the Author:　　　　　　　　 Date:]);v(22pt)
      cen([Notice of Copyright]);v(17pt)
      par([I fully understand the regulations of East China University of Political Science and Law regarding the retention and use of thesises and dissertations. The university has the right to retain copies of submitted papers, allow papers to be viewed and borrowed, and create CDs. The university can publish all or part of the content of the thesis, and can use photocopying, reduction, or other copying methods to save the papers. At the same time, the university has the right to add this thesis or dissertation to the National Database. Confidential papers shall comply with this regulation after decryption.])
      v(10pt);par([Signature of the Author:　　　 Signature of the Supervisor:　　　 Date:])
    }
  }
  if not blind and g("spine")==true{
    page(width:25mm,height:297mm,margin:(x:2mm,y:13mm),header:none,footer:none,numbering:none,
      stack(dir:ttb,spacing:10pt,
        block(height:152mm,width:100%,align(center+horizon,rotate(90deg,block(width:150mm,cen(meta.title,s:13pt))))),
        block(height:53mm,width:100%,align(center+horizon,rotate(90deg,block(width:51mm,cen(names.join(", "),s:12pt))))),
        block(height:48mm,width:100%,align(center+horizon,rotate(90deg,block(width:47mm,cen([华东政法大学],s:13pt,font:zh-serif)))))))
  }
}
