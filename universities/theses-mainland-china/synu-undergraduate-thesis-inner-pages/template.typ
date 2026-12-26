#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let exist(k)=s(k) not in (none,[],[ ])
  let sci=m("discipline")=="science"
  let names=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  set document(title:m("title"),author:names)
  set page(paper:"a4",margin:(left:27mm,right:20mm,top:20mm,bottom:20mm),numbering:none)
  set text(font:zh-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:11pt,spacing:11pt,first-line-indent:(amount:2em,all:true))
  let centered(t,lang:zh-serif,size:16pt)=block(width:100%,above:11pt,below:11pt,sticky:true,{
    set text(font:lang,size:size,weight:"bold")
    set par(first-line-indent:0pt,justify:false,leading:23pt-size,spacing:23pt-size)
    align(center,t)
  })
  let nodes(c)=if c.has("children"){c.children}else{(c,)}
  if m("title")!=""{centered(m("title"))}
  if exist("abstract") or exist("abstract-en"){
    if exist("abstract"){
      block(width:100%,{
        set par(first-line-indent:0pt,justify:true)
        [#strong[摘要：]#s("abstract")]
        if meta.keywords_list.len()>0{parbreak();[#strong[关键词：]#meta.keywords_list.join("；")]}
      })
    }
    if exist("abstract-en"){
      {
        set text(font:latin-serif)
        if m("title_en")!=""{centered(m("title_en"),lang:latin-serif,size:14pt)}
        set par(first-line-indent:0pt,justify:true)
        [#strong[Abstract: ]#s("abstract-en")]
        if meta.at("keywords_en_list",default:()).len()>0{
          parbreak()
          [#strong[Keywords: ]#meta.at("keywords_en_list",default:()).join("; ")]
        }
      }
    }
    pagebreak(weak:true)
  }
  if nodes(slots.body).any(c=>c.func()==heading) or exist("bibliography") or exist("appendix"){
    centered([目　录])
    {
      set par(first-line-indent:0pt,justify:false,leading:11pt,spacing:11pt)
      outline(title:none,depth:3,indent:1em)
    }
    pagebreak(weak:true)
  }
  set page(numbering:"1",number-align:center+bottom)
  counter(page).update(1)
  let number(..args)={
    let ns=args.pos()
    let n=ns.last()
    if sci{
      if ns.len()==1{numbering("1.",n)}else{numbering("1.1.1",..ns)}
    }else if ns.len()==1{[#numbering("一",n)、]}
    else if ns.len()==2{[（#numbering("一",n)）]}
    else if ns.len()==3{[#n、]}
    else if ns.len()==4{numbering("（1）",n)}
    else if ns.len()==5{numbering("①",n)}
    else{numbering("1.",n)}
  }
  set heading(numbering:number)
  show heading:h=>{
    let fs=if h.level==1{14pt}else{12pt}
    set text(font:zh-serif,size:fs,weight:"bold")
    set par(first-line-indent:0pt,justify:false,leading:23pt-fs,spacing:23pt-fs)
    block(width:100%,above:if h.level==1{14pt}else{12pt},below:11pt,sticky:true,
      if h.numbering==none{align(center,h)}else{align(left,h)})
  }
  set figure(numbering:"1",gap:7pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
  set math.equation(numbering:"(1)",supplement:[式])
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  slots.body
  if exist("bibliography") or exist("bib_manual"){
    heading([参考文献],numbering:none)
    {
      set par(first-line-indent:0pt,leading:11pt,spacing:11pt)
      if slots.bib_entries.len()>0{
        if exist("bib_manual"){s("bib_manual")}
        oni-bib-default(mode:"grid",entries:slots.bib_entries,leading:11pt,entry-spacing:11pt)
      }else if exist("bibliography"){
        render-bib(s("bibliography"),size:12pt,leading:11pt,entry-spacing:11pt)
      }else if exist("bib_manual"){s("bib_manual")}
    }
  }
  if exist("appendix"){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:(..n)=>{
      let ns=n.pos()
      if ns.len()==1{[附录 #numbering("A",ns.first())]}else{numbering("A.1",..ns)}
    })
    if not nodes(s("appendix")).any(c=>c.func()==heading and c.depth==1){heading([])}
    s("appendix")
  }
  if exist("acknowledgements") and not meta.is_blind{
    heading([致谢],numbering:none)
    s("acknowledgements")
  }
}
