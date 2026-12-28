#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      block(sticky:true,below:6pt,p.captions)
      p.body
      if p.note!=none{p.note}
    }else{
      p.body
      if p.note!=none{p.note}
      p.captions
    }
    p.footnotes
  })
  let vmeta(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let exists(k)=slot(k) not in (none,[],[ ])
  let subject=meta.at("discipline",default:"stem")
  let work=meta.at("work_type",default:"thesis")
  let author-names=if meta.is_blind{()}else{meta.authors.map(a=>a.name).filter(x=>x!="")}
  set document(title:vmeta("title"),author:author-names)
  set text(font:zh-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:3pt,spacing:3pt,justify:true)
  let head=if work=="design"{[长春理工大学本科毕业设计]}else{[长春理工大学本科毕业论文]}
  set page(paper:"a4",margin:(top:25.4mm,bottom:25.4mm,left:31.7mm,right:31.7mm),
    numbering:"I",number-align:center+bottom,
    header:block(width:100%,{
      set text(font:zh-serif,size:10.5pt)
      set par(first-line-indent:0pt,leading:2.5pt,spacing:2.5pt,justify:false)
      align(center,head)
      v(3pt)
      line(length:100%,stroke:.5pt)
    }),
    footer:context{
      set text(font:zh-serif,size:9pt)
      set par(first-line-indent:0pt)
      align(center,counter(page).display("I"))
    })
  let page-title(body,face:zh-serif,outline-entry:false)={
    show heading:h=>block(width:100%,above:0pt,below:15pt,sticky:true,{
      set text(font:face,size:16pt,weight:"bold")
      set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
      align(center,h.body)
    })
    heading(body,numbering:none,outlined:outline-entry)
  }
  let nodes(c)=if c.has("children"){c.children}else{(c,)}
  if exists("abstract"){
    page-title([摘 要],outline-entry:true)
    slot("abstract")
    if meta.keywords_list.len()>0{
      v(15pt)
      block(width:100%,{
        set text(font:zh-sans,weight:"bold")
        set par(first-line-indent:0pt,justify:false)
        [关键词：#meta.keywords_list.join("　　")]
      })
    }
    pagebreak(weak:true)
  }
  if exists("abstract-en"){
    page-title([Abstract],face:latin-serif,outline-entry:true)
    {
      set text(font:latin-serif)
      slot("abstract-en")
      if meta.at("keywords_en_list",default:()).len()>0{
        v(15pt)
        block(width:100%,{
          set par(first-line-indent:0pt,justify:false)
          [Key words: #meta.at("keywords_en_list",default:()).join("; ")]
        })
      }
    }
    pagebreak(weak:true)
  }
  if nodes(slots.body).any(x=>x.func()==heading) or exists("bibliography") or exists("appendix") or exists("acknowledgements"){
    page-title([目 录])
    {
      set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
      outline(title:none,depth:3,indent:1em)
    }
    pagebreak(weak:true)
  }else if not exists("abstract") and not exists("abstract-en"){
    page-title(vmeta("title"))
    if author-names.len()>0{align(center,author-names.join("、"))}
  }
  set page(numbering:"1",number-align:center+bottom,
    footer:context{
      set text(font:zh-serif,size:9pt)
      set par(first-line-indent:0pt)
      align(center,counter(page).display("1"))
    })
  counter(page).update(1)
  let heading-number(..n)={
    let a=n.pos()
    if subject=="humanities"{
      if a.len()==1{[#numbering("一",a.first())、]}
      else if a.len()==2{[（#numbering("一",a.last())）]}
      else if a.len()==3{numbering("1.",a.last())}
      else if a.len()==4{numbering("（1）",a.last())}
      else if a.len()==5{numbering("①",a.last())}
      else{numbering("1.",a.last())}
    }else if a.len()==1{
      if subject=="languages"{numbering("I",a.first())}else{[第#str(a.first())章]}
    }else{numbering("1.1.1",..a)}
  }
  set heading(numbering:heading-number)
  let reset-objects()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  show heading:h=>{
    let fs=if h.level==1{16pt}else if h.level==2{14pt}else{12pt}
    if h.level==1{
      pagebreak(weak:true)
      reset-objects()
    }
    set text(font:zh-serif,size:fs,weight:"bold")
    set par(first-line-indent:0pt,justify:false,leading:fs*.25,spacing:fs*.25)
    block(width:100%,above:if h.level==1{16pt}else if h.level==2{12pt}else{8pt},below:6pt,sticky:true,
      if h.level==1{align(center,h)}else{pad(left:24pt,align(left,h))})
  }
  set figure(numbering:n=>[#counter(heading).get().first()-#n],gap:6pt)
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure(supplement:[图])
  set math.equation(numbering:n=>[(#counter(heading).get().first()-#n)],supplement:[式])
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set text(font:zh-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
  set footnote(numbering:"1")
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  slots.body
  if exists("bibliography") or exists("bib_manual"){
    heading([参考文献],numbering:none)
    {
      set text(size:10.5pt)
      if slots.bib_entries.len()>0{
        if exists("bib_manual"){slot("bib_manual")}
        oni-bib-default(mode:"grid",entries:slots.bib_entries,leading:10.5pt*.25,entry-spacing:10.5pt*.25)
      }else if exists("bibliography"){
        render-bib(slot("bibliography"),size:10.5pt,leading:10.5pt*.25,entry-spacing:10.5pt*.25)
      }else if exists("bib_manual"){slot("bib_manual")}
    }
  }
  if exists("acknowledgements") and not meta.is_blind{
    heading([致谢],numbering:none)
    slot("acknowledgements")
  }
  if exists("appendix"){
    counter(heading).update(0)
    set heading(numbering:(..n)=>{
      let a=n.pos()
      if a.len()==1{[附录 #numbering("A",a.first())]}else{numbering("A.1",..a)}
    })
        show heading.where(level:1):it=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      it
    }
    set figure(numbering:n=>numbering("A1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A1",counter(heading).get().first(),n))])
    if not nodes(slot("appendix")).any(x=>x.func()==heading and x.depth==1){heading([附录 A],numbering:none);counter(heading).update(1)}
    slot("appendix")
  }
}
