#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let g(k)={let d=meta.at(k,default:"");if d==none{""}else{str(d)}}
  let blind=meta.is_blind
  let private(k)=if blind{""}else{g(k)}
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let face=latin-serif+zh-serif
  let hei=latin-sans+zh-sans
  let geo=(paper:"a4",margin:(x:3.17cm,y:2.54cm))
  let next()=pagebreak(weak:true)
  let levels(..v)={
    let n=v.pos()
    if n.len()==1{[ #numbering("一",n.last())、]}
    else if n.len()==2{[（#numbering("一",n.last())）]}
    else if n.len()==3{numbering("1.",n.last())}
    else{[（#n.last()）]}
  }
  let center-line(t,n:16pt,f:face,w:"bold",step:20pt)=block(width:100%,above:0pt,below:0pt,{
    set par(first-line-indent:0pt,leading:calc.max(0pt,step - n),spacing:calc.max(0pt,step - n),justify:false)
    align(center,text(t,font:f,size:n,weight:w))
  })
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:8pt,spacing:8pt)
  page(..geo,header:none,footer:none,numbering:none,{
    v(1fr);center-line([本科毕业论文（设计）正文],n:26pt,step:34pt)
    v(65pt);center-line([题目：#meta.title],n:16pt,step:24pt)
    v(28pt)
    align(center,block(width:100mm,{
      set text(size:16pt);set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
      let rows=(([学　院：],private("college")),([班　级：],private("class_name")),([学　号：],private("student_id")),
        ([学生姓名：],names.join("、")),([指导教师姓名：],private("advisor")))
      grid(columns:(0pt,42mm,1fr),align:(center+horizon,left+horizon,left+horizon),
        ..rows.map(((l,r))=>(box(width:0pt,height:35pt),l,block(inset:(y:3pt),r))).flatten())
    }))
    v(75pt)
  })
  let note-n(n)=if n<=20{str.from-unicode(9311+n)}else{str(n)}
  let bands=calc.max(1,calc.ceil((meta.title.clusters().len()+13)/42))
  let head={
    counter(footnote).update(0)
    block(width:100%,height:if bands==1{38pt}else{35pt+11pt*(bands - 1)},{
      set text(size:9pt);set par(first-line-indent:0pt,leading:2pt,spacing:0pt,justify:false)
      place(top+left,dy:10pt,[毕业论文（设计）：正文])
      place(top+left,dy:25pt,block(width:100%,[毕业论文（设计）题目：#meta.title]))
    })
  }
  let foot=context align(center,text(font:latin-serif,size:9pt)[#"-" #counter(page).display("1") #"-"])
  set page(..geo,header:head,header-ascent:0pt,footer:foot,footer-descent:11.5pt,numbering:"1")
  counter(page).update(1)
  let ordinary-abs(t,c,keys,en:false)={
    set text(font:if en{latin-serif}else{face})
    if t!=""{
      v(20pt);center-line(t,f:if en{latin-serif}else{hei});v(20pt)
    }
    let tag=if en{[Abstract: ]}else{[摘　要：]}
    [#strong(tag)#c]
    if keys.len()>0{
      let k=if en{[Keywords: ]}else{[关键词：]}
      par([#strong(k)#keys.join(if en{", "}else{"；"})])
    }
  }
  if "abstract" in slots{
    if g("date")!=""{center-line(g("date"),w:"regular")}
    ordinary-abs(meta.title,slots.abstract,meta.keywords_list)
  }
  if "abstract-en" in slots{next();ordinary-abs(g("title_en"),slots.at("abstract-en"),meta.keywords_en_list,en:true)}
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let main=nodes(slots.body)
  set heading(numbering:levels)
  show heading:hd=>{
    let d=hd.level;let n=if d==1{14pt}else{12pt}
    let count=if hd.numbering==none{[]}else{context [#counter(heading).display(hd.numbering)]}
    let line=[#count#hd.body]
    if d>=4{[#line#h(.55em)]}
    else{
      set text(font:face,size:n)
      set par(first-line-indent:0pt,leading:if d==1{14pt}else{8pt},spacing:if d==1{14pt}else{8pt},justify:false)
      block(width:100%,sticky:true,above:if d==1{20pt}else{0pt},below:if d==1{20pt}else{0pt},
        align(if d==1{center}else{left},if d==1{line}else{pad(left:24pt,line)}))
    }
  }
  if main.any(x=>x.func()==heading){
    next();v(20pt);center-line([正文目录],f:hei);v(20pt)
    show outline.entry:it=>link(it.element.location(),{
      set text(font:face,size:12pt);set par(first-line-indent:0pt,leading:8pt,spacing:8pt,justify:false)
      it.indented(if it.prefix()==none{none}else{[#it.prefix()#h(.4em)]},[
        #it.body()#h(.3em)#box(width:1fr,repeat[.])#h(.3em)#it.page()
      ])
    })
    outline(title:none,depth:2,indent:2em)
  }
  next()
  counter(page).update(1)
  set footnote(numbering:note-n)
  show footnote.entry:set text(font:face,size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
  set figure.caption(separator:h(.7em))
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  set table(stroke:none,align:center+horizon,inset:(x:2pt,y:2.5pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
  show figure.where(kind:table):f=>{
    show table:t=>{
      let a=t.children.at(0,default:none)
      if a!=none and a.func()==table.header and not t.children.any(x=>x.func()==table.hline){
        let repeat=table.cell(colspan:a.children.len(),inset:0pt,context if here().page()>f.location().page(){
          block(width:100%,inset:(bottom:5pt),align(center,[表 #counter(figure.where(kind:table)).at(f.location()).first()（续）]))
        })
        table(columns:t.columns,rows:t.rows,inset:t.inset,align:t.align,
          table.header(repeat,table.hline(stroke:1pt),..a.children,table.hline(stroke:.6pt)),
          ..t.children.slice(1),table.hline(stroke:1pt))
      }else{t}
    }
    f
  }
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  let run=false
  if main.any(x=>x.func()==heading and x.depth==1){v(20pt)}
  for x in main{
    if x.func()==heading and x.depth>=4{parbreak();x;run=true}
    else if run and x.func()==parbreak{}
    else{x;if x.func()!=metadata{run=false}}
  }
  let section(t,c)={
    next();v(20pt);heading(t,numbering:none);c
  }
  if slots.bibliography not in (none,[],[ ]) and "bibliography" in slots{
    section([参考文献],render-bib({slots.at("bib_manual", default: none);if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries)}},size:10.5pt,leading:9.5pt,entry-spacing:9.5pt,hanging-indent:2em))
  }
  if "appendix" in slots{section([附录],{set heading(numbering:none,outlined:false);slots.appendix})}
  if not blind and "acknowledgements" in slots{section([致谢],slots.acknowledgements)}
}
