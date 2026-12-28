#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let render-appendix(doc) = {
    if doc in (none, [], [ ]) { return }
    counter(heading).update(0)
    set heading(numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    }, supplement: [附录])
    let part(run) = if run.len() > 0 { context {
      let letter = numbering("A", calc.max(1, counter(heading).get().first()))
      let num(n) = letter + str(n)
      show figure.where(kind: image): set figure(numbering: num)
      show figure.where(kind: table): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      run.join()
    }}
    let items = if doc.func() == [].func() { doc.children } else { (doc,) }
    let run = ()
    if not items.any(it => it.func() == heading and it.depth == 1) {
      heading[ ]
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items {
      if it.func() == heading and it.depth == 1 {
        part(run)
        run = ()
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        it
      } else { run.push(it) }
    }
    part(run)
  }
  show:oni-academic-defaults
  show:oni-caption-en-above
  let nonempty(x)=x not in (none,"",[],[ ])
  let val(k)=meta.at(k,default:"")
  let sec(k)=slots.at(k,default:none)
  let authors=if meta.is_blind{()}else{meta.authors}
  let organizations=authors.map(a=>a.at("affiliation_list",default:())).flatten()
  let places=organizations.map(a=>a.name).filter(nonempty).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  // Manuscripts use A4 single column and 1.5 line spacing, rather than the publisher's columns.
  set page(paper:"a4",margin:(x:25mm,y:24mm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,lang:"zh",size:11pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  let band(c,size:10.5pt,font:zh-serif,w:"regular",pos:left,after:6pt,keep:false)=block(width:100%,below:after,sticky:keep,{
    set text(font:font,size:size,weight:w)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:pos==left)
    align(pos,c)
  })
  let names(en:false)=authors.map(a=>{
    let translated=a.at("name_en",default:"")
    if en and nonempty(translated){translated}else{a.name}
    let indices=a.at("affiliation_list",default:()).map(x=>x.name).filter(x=>x in places).dedup().map(x=>str(places.position(y=>y==x)+1))
    if places.len()>1 and indices.len()>0{super(indices.join(","))}
    if a.at("corresponding",default:false){super(text("*"))}
  }).join(if en{", "}else{"，"})
  let institutes(en:false)={
    let selected=()
    for(i,u) in places.enumerate(){
      let x=organizations.find(a=>a.name==u and nonempty(a.at("name_en",default:"")))
      let d=if en{if x!=none{x.name_en}}else{u}
      if nonempty(d){selected.push(if places.len()>1{[#(i+1). #d]}else{d})}
    }
    selected.join(if en{"; "}else{"；"})
  }
  band(meta.title,font:zh-strong,size:18pt,w:"bold",pos:center,after:10pt,keep:true)
  if authors.len()>0{
    band(names(),font:zh-kai,size:13pt,pos:center,keep:true)
    if nonempty(institutes()){band([（#institutes()）],size:10pt,pos:center,after:10pt)}
  }
  if nonempty(sec("abstract")){band([#strong[摘　要：]#sec("abstract")],keep:meta.keywords_list.len()>0)}
  if meta.keywords_list.len()>0{band([#strong[关键词：]#meta.keywords_list.join("；")])}
  let codes=()
  for(k,l) in (("clc","中图分类号："),("document_code","文献标志码：")){
    if nonempty(val(k)){codes.push([#strong(l)#val(k)])}
  }
  if codes.len()>0{band(codes.join(h(2em)),size:9.5pt)}
  if nonempty(val("title_en")) or nonempty(sec("abstract-en")) or meta.keywords_en_list.len()>0{
    if nonempty(val("title_en")){band(val("title_en"),font:latin-serif,size:13pt,w:"bold",pos:center,keep:true)}
    if authors.len()>0{
      band(names(en:true),font:latin-serif,size:11pt,pos:center,keep:true)
      if nonempty(institutes(en:true)){band(emph([( #institutes(en:true) )]),font:latin-serif,size:10pt,pos:center)}
    }
    if nonempty(sec("abstract-en")){band([#strong[Abstract: ]#sec("abstract-en")],font:latin-serif,keep:meta.keywords_en_list.len()>0)}
    if meta.keywords_en_list.len()>0{band([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif,after:12pt)}
  }
  if not meta.is_blind{
    let first=(("received_date","收稿日期："),("author_bio","作者简介："),("corresponding_info","* 通信作者："),("funding","基金项目：")).filter(x=>nonempty(val(x.first())))
    if first.len()>0{
      let note=block(width:100%,{
        line(length:28%,stroke:.5pt)
        for(k,l) in first{band([#strong(l)#val(k)],size:9pt,after:3pt)}
      })
      context{if measure(note,width:160mm).height < 50mm{place(bottom,float:true,clearance:8pt,note)}else{note}}
    }
  }
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,size:12pt)
  show heading.where(level:1):set text(size:13pt,weight:"bold")
  show heading:set align(left)
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set block(above:9pt,below:7pt,sticky:true)
  show ref:it=>if it.element!=none and it.element.func()==heading and it.element.numbering==none{link(it.target,it.element.body)}else{it}
  set figure(numbering:"1")
  show figure:set block(above:7pt,below:7pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:4pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(size:10pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show table.cell:set text(size:9.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show:oni-figures.with(layout:p=>{
    p.words
    if p.kind==table{
      block(width:100%,sticky:true,below:7pt,align(center,p.captions))
      align(center,p.body)
    }else{
      align(center,p.body)
      align(center,p.captions)
    }
    if p.note!=none{block(width:100%,above:4pt,align(left,text(size:9pt,p.note)))}
    p.footnotes
  })
  set math.equation(numbering:"(1)",number-align:end)
  if nonempty(sec("body")){sec("body")}
  if nonempty(sec("appendix")){render-appendix(sec("appendix"))}
  if not meta.is_blind and nonempty(sec("acknowledgements")){heading(numbering:none)[致谢];sec("acknowledgements")}
  if nonempty(sec("bibliography")){
    band([参考文献：],font:zh-strong,size:12pt,keep:true)
    {set par(justify:false);render-bib(sec("bibliography"),size:10pt,leading:4pt,entry-spacing:4pt)}
  }
  if not meta.is_blind and nonempty(val("contact_address")){band([#strong[联系方式：]#val("contact_address")],size:9.5pt)}
}
