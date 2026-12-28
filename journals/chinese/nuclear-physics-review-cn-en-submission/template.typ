#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let meta = {
    let out = meta
    if meta.is_blind {
      for (key, safe) in (("data_availability","anonymous_data_availability"), ("data_availability_en","anonymous_data_availability_en"),) { out.insert(key, meta.at(safe, default: "")) }
    }
    out
  }
  show:oni-academic-defaults
  let en = meta.lang_code=="en"
  let bf = if en {latin-serif} else {zh-serif}
  let lead=5.25pt
  let has(v)=v not in (none,[],[ ],"",())
  let s(k)=slots.at(k,default:none)
  let p(k)=meta.at(k,default:"")
  let a=if meta.is_blind{()}else{meta.authors}
  let all=a.map(x=>x.affiliation_list).flatten()
  let units=all.map(u=>u.name).filter(has).dedup()
  let idx(u)=str(units.position(x=>x==u)+1)
  let eu(u)=all.find(x=>x.name==u and has(x.at("name_en",default:none)))
  let authors(english:false)=a.map(x=>{
    let n=x.at(if english{"name_en"}else{"name"},default:"")
    let nums=x.affiliation_list.map(u=>u.name).filter(u=>u in units and (not english or eu(u)!=none)).dedup().map(idx)
    let m=if x.at("corresponding",default:false){"*"}else{""}
    if has(n){[#n#if units.len()>1 and nums.len()>0 or m!=""{super(nums.join(",")+m)}]}
  }).filter(has).join(if english or en{", "}else{"，"})
  let addresses(english:false)=units.filter(u=>not english or eu(u)!=none).map(u=>[#if units.len()>1{[#idx(u). ]}#if english{eu(u).name_en}else{u}])
  let mails=a.filter(x=>x.at("corresponding",default:false)).map(x=>x.at("email",default:"")).filter(has).dedup()
  set document(title:meta.title,author:a.map(x=>x.name))
  // The current Word submission template is one column, unlike the printed journal.
  set page(paper:"a4",margin:(x:20mm,y:22mm),numbering:"1",number-align:center)
  set text(font:bf,size:10.5pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let row(c,size:10.5pt,font:bf,bold:false,a:left,space:lead,sticky:false)=if has(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:calc.max(3pt,size*.5),spacing:lead,justify:a==left and not bold)
      align(a,c)
    })
  }
  row(meta.title,size:if en{16pt}else{22pt},font:if en{latin-serif}else{zh-strong},bold:true,a:center,sticky:true)
  row(authors(),size:if en{9pt}else{14pt},font:if en{latin-serif}else{zh-fangsong},a:center,sticky:units.len()>0)
  let u=addresses()
  if u.len()>0{row(emph([(#u.join("; "))]),size:9pt,font:if en{latin-serif}else{zh-fangsong},a:center,sticky:true)}
  show footnote.entry:set text(size:7.5pt,font:bf)
  show footnote.entry:set par(first-line-indent:0pt,leading:3.75pt,spacing:3.75pt)
  let fund=if en{p("funding_en")}else{p("funding")}
  let bio=if en{p("author_bio_en")}else{p("author_bio")}
  if not meta.is_blind and ((fund,bio,p("correspondence")).any(has) or mails.len()>0){
    footnote(numbering:_=>[],{
      if has(fund){[#strong[ #if en{[Foundation item: ]}else{[基金项目：]}]#fund];parbreak()}
      if has(bio){[#strong[#if en{[Biography: ]}else{[作者简介：]}]#bio];parbreak()}
      if has(p("correspondence")) or mails.len()>0{[#strong[#if en{[Corresponding author: ]}else{[通信作者：]}]#p("correspondence")#if mails.len()>0{[ E-mail: #mails.join("; ")]}]}
    })
    counter(footnote).update(0)
  }
  if has(s("abstract")){
    block(width:100%,inset:(left:2em),{
      row([#strong[#if en{[Abstract: ]}else{[摘要：]}]#s("abstract")],font:if en{latin-serif}else{zh-fangsong},size:if en{9pt}else{10.5pt})
    })
  }
  if meta.keywords_list.len()>0{
    row([#strong[#if en{[Key words: ]}else{[关键词：]}]#meta.keywords_list.join(if en{"; "}else{"；"})])
  }
  if has(p("clc")) or has(p("document_code")){
    row([#if has(p("clc")){[#strong[#if en{[CLC number: ]}else{[中图分类号：]}]#p("clc")]}#if has(p("document_code")){h(2em);[#strong[#if en{[Document code: ]}else{[文献标志码：]}]#p("document_code")]}])
  }
  set heading(numbering:"1.1")
  show heading:set text(font:if en{latin-serif}else{zh-strong},size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show heading:it=>block(width:100%,above:lead,below:lead,sticky:true,[#if it.numbering!=none{counter(heading).display(it.numbering);h(.8em)}#it.body])
  show:oni-figures.with(translated:if en{(:)}else{(image:[Fig.],table:[Table])},layout:parts=>{
    let caption=block(width:100%,sticky:parts.above,above:if parts.above{0pt}else{4pt},below:if parts.above{4pt}else{0pt},{
      set text(font:if parts.above and not en{zh-strong}else{bf},size:9pt,weight:if parts.above{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
      align(center,parts.captions)
    })
    if parts.above{caption;parts.body}else{parts.body;caption}
    if parts.note!=none{block(width:100%,above:3pt,below:3pt,align(left,text(size:7.5pt,parts.note)))}
    parts.footnotes
  })
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:if en{[Fig.]}else{[图]})
  show figure.where(kind:table):set figure(supplement:if en{[Table]}else{[表]})
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:6pt,below:6pt)
  set figure.caption(separator:h(.5em))
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set text(font:bf,size:7.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:3.75pt,spacing:3.75pt,justify:false)
  set math.equation(numbering:"(1)",number-align:right,supplement:if en{[Eq.]}else{[式]})
  if has(s("body")){s("body")}
  if has(s("appendix")){
    let app-label = if en { [Appendix] } else { [附录] }
    let app = s("appendix")
    let app-number(..args) = {
      let ns = args.pos()
      if ns.len() == 1 { [#app-label #numbering("A", ns.first())] } else { numbering("A.1", ..ns) }
    }
    let app-item-number(n) = [#numbering("A", calc.max(1, counter(heading).get().at(0, default: 1)))#n]
    set heading(numbering: app-number, supplement: app-label)
    counter(heading).update(0)
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(math.equation).update(0)
    show heading.where(level: 1): h => {
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
      h
    }
    show figure.where(kind: image): set figure(numbering: app-item-number)
    show figure.where(kind: table): set figure(numbering: app-item-number)
    show math.equation.where(block: true): set math.equation(numbering: n => [(#app-item-number(n))])
    let children = app.at("children", default: (app,))
    if not children.any(h => h.func() == heading and h.depth == 1) {
      heading(numbering: none, [#app-label A])
      counter(heading).update(1)
    }
    app
  }
  if not meta.is_blind and has(s("acknowledgements")){row([#strong[#if en{[Acknowledgements: ]}else{[致谢：]}]#s("acknowledgements")])}
  let dat=if en{p("data_availability_en")}else{p("data_availability")}
  if has(dat){row([#strong[#if en{[Data availability statement: ]}else{[数据可用性声明：]}]#dat])}
  if has(s("bib_manual")) or has(s("bibliography")){
    row(if en{[References:]}else{[参考文献：]},font:if en{latin-serif}else{zh-strong},bold:true,sticky:true)
    render-bib(s("bibliography"),size:9pt,leading:4.5pt,hanging-indent:2em)
  }
  if en{
    row(p("title_zh"),font:zh-strong,size:16pt,bold:true,a:center,sticky:true)
    if not meta.is_blind{
      row(p("authors_zh"),font:zh-fangsong,size:9pt,a:center,sticky:true)
      row(p("affiliations_zh"),font:zh-fangsong,size:9pt,a:center,sticky:true)
    }
    if has(p("abstract_zh")){row([#strong[摘要：]#p("abstract_zh")],font:zh-fangsong,size:9pt)}
    if has(p("keywords_zh")){row([#strong[关键词：]#p("keywords_zh")],font:zh-serif,size:9pt)}
    if not meta.is_blind and has(p("funding")){row([#strong[基金项目：]#p("funding")],font:zh-serif,size:8pt)}
  }else{
    row(p("title_en"),font:latin-serif,size:16pt,bold:true,a:center,sticky:true)
    row(authors(english:true),font:latin-serif,size:9pt,a:center,sticky:true)
    let u=addresses(english:true)
    if u.len()>0{row(emph([(#u.join("; "))]),font:latin-serif,size:9pt,a:center,sticky:true)}
    if has(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif,size:9pt)}
    if meta.keywords_en_list.len()>0{row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif,size:9pt)}
    if not meta.is_blind and has(p("funding_en")){row([#strong[Foundation item: ]#p("funding_en")],font:latin-serif,size:8pt)}
  }
}
