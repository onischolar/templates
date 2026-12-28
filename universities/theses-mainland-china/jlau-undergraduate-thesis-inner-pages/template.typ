#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]),layout:p=>{
    let cap=text(font:zh-strong,size:if p.kind==image{9pt}else{10.5pt},p.captions)
    if p.above{
      p.words
      block(width:100%,sticky:true,below:6pt,cap)
      p.body
    }else{
      p.body
      block(width:100%,above:4pt,cap)
    }
    if p.note!=none{block(above:4pt,text(font:zh-fangsong,size:9pt,p.note))}
    p.footnotes
  })
  let m(k)=meta.at(k,default:"")
  let c(k)=slots.at(k,default:none)
  let present(k)=c(k) not in (none,[],[ ])
  let art=m("discipline")=="humanities"
  let names=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  set document(title:m("title"),author:names)
  set text(font:zh-fangsong,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:8pt,spacing:8pt)
  set page(paper:"a4",margin:25mm,numbering:"I",number-align:center+bottom)
  let title-row(t,face:zh-sans,fs:16pt,side:center)=block(width:100%,above:10pt,below:10pt,sticky:true,{
    set text(font:face,size:fs,weight:"bold")
    set par(first-line-indent:0pt,justify:false,leading:calc.max(4pt,20pt-fs),spacing:calc.max(4pt,20pt-fs))
    align(side,t)
  })
  let nodes(x)=if x.has("children"){x.children}else{(x,)}
  if nodes(slots.body).any(x=>x.func()==heading) or present("abstract") or present("abstract-en") or present("bibliography") or present("appendix") {
    title-row([目　录],fs:14pt)
    {
      set par(first-line-indent:0pt,justify:false,leading:8pt,spacing:8pt)
      outline(title:none,depth:4,indent:0pt)
    }
    pagebreak(weak:true)
  }
  let invisible(h)={
    show heading:_=>[]
    heading(h,numbering:none,outlined:true)
  }
  if present("abstract") or present("abstract-en"){
    if m("title")!=""{title-row(m("title"))}
    if present("abstract"){
      invisible([摘要])
      {
        set text(font:zh-kai)
        set par(first-line-indent:0pt,justify:true)
        [#strong[摘要：]#c("abstract")]
        if meta.keywords_list.len()>0{
          parbreak()
          [#strong[关键词：]#meta.keywords_list.join("；")]
        }
      }
    }
    if present("abstract-en"){
      if m("title_en")!=""{title-row(m("title_en"),face:latin-serif)}
      invisible([Abstract])
      {
        set text(font:latin-serif)
        set par(first-line-indent:0pt,justify:true)
        [#strong[Abstract: ]#c("abstract-en")]
        if meta.at("keywords_en_list",default:()).len()>0{
          parbreak()
          [#strong[Keywords: ]#meta.at("keywords_en_list",default:()).join("; ")]
        }
      }
    }
    pagebreak(weak:true)
  }else if not nodes(slots.body).any(x=>x.func()==heading){
    title-row(m("title"))
    if names.len()>0{align(center,names.join("、"))}
  }
  set page(numbering:"1",number-align:center+bottom)
  counter(page).update(1)
  counter(heading).update(0)
  let numer(..n)={
    let a=n.pos()
    if not art{numbering("1.1.1.1",..a)}
    else if a.len()==1{numbering("一",a.first())}
    else if a.len()==2{numbering("（一）",a.last())}
    else if a.len()==3{numbering("1",a.last())}
    else if a.len()==4{numbering("（1）",a.last())}
    else if a.len()==5{numbering("①",a.last())}
    else{numbering("1.",a.last())}
  }
  set heading(numbering:numer)
  let reset-figures()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
  }
  show heading:h=>{
    if h.level==1{reset-figures()}
    let fs=if h.level<=2{14pt}else{12pt}
    set text(font:zh-sans,size:fs,weight:"bold")
    set par(first-line-indent:0pt,justify:false,leading:20pt-fs,spacing:20pt-fs)
    block(width:100%,above:if h.level==1{12pt}else{9pt},below:8pt,sticky:true,
      if h.numbering==none{align(center,h)}else{align(left,h)})
  }
  set figure(numbering:n=>[#counter(heading).get().first()-#n],gap:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
  set table(align:left+top,inset:4pt,stroke:(_,y)=>if y==0{(top:1pt,bottom:0.75pt)})
  show table.cell:set text(font:zh-fangsong,size:9pt)
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
  set math.equation(numbering:"（公式1）",supplement:[公式])
  slots.body
  if present("bibliography") or present("bib_manual"){
    heading([参考文献],numbering:none)
    {
      set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
      if slots.bib_entries.len()>0{
        if present("bib_manual"){c("bib_manual")}
        oni-bib-default(mode:"grid",entries:slots.bib_entries,leading:8pt,entry-spacing:8pt)
      }else if present("bibliography"){
        render-bib(c("bibliography"),size:12pt,leading:8pt,entry-spacing:8pt)
      }else if present("bib_manual"){c("bib_manual")}
    }
  }
  if present("acknowledgements") and not meta.is_blind{
    heading([致　谢],numbering:none)
    c("acknowledgements")
  }
  if present("appendix"){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:(..n)=>{
      let a=n.pos()
      if a.len()==1{[附录 #numbering("A",a.first()) ]}else{numbering("A.1",..a)}
    })
    set figure(numbering:n=>[#counter(heading).get().first()-#n])
    counter(math.equation).update(0)
    set math.equation(numbering:"（附公式1）")

    let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附录 " + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:[节])
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none)[附录]}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }
    render-appendix(c("appendix"))
  }
}
