#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  let render-appendix(doc, appendix-label: "附录") = {
    if doc in (none, [], [ ]) { return }
    counter(heading).update(0)
    set heading(numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { appendix-label + " " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    }, supplement: text(appendix-label))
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
  show: oni-academic-defaults
  let filled(x)=x not in (none,"",[],[ ])
  let field(k)=meta.at(k,default:"")
  let part(k)=slots.at(k,default:none)
  let en=field("manuscript_language")=="en"
  let authors=if meta.is_blind{()}else{meta.authors}
  let affiliations=authors.map(a=>a.at("affiliation_list",default:())).flatten()
  let unit-names=affiliations.map(a=>a.name).filter(filled).dedup()
  set document(title:if en and filled(field("title_en")){field("title_en")}else{meta.title},author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:25mm,y:25mm),numbering:"1",number-align:bottom+center)
  set text(font:if en{latin-serif.slice(0,3)+zh-serif}else{zh-serif},size:11pt,lang:if en{"en"}else{"zh"},top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.5pt,spacing:5.5pt,justify:true)
  show footnote.entry:set text(font:if en{latin-serif.slice(0,3)+zh-serif}else{zh-serif},size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  let row(c,size:10.5pt,font:zh-serif,weight:"regular",alignment:left,gap:5pt,keep:false)=block(width:100%,sticky:keep,below:gap,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:alignment==left)
    align(alignment,c)
  })
  let names(english:false)=authors.map(a=>{
    let tr=a.at("name_en",default:"")
    if english and filled(tr){tr}else{a.name}
    let ids=a.at("affiliation_list",default:()).map(u=>u.name).filter(x=>x in unit-names).dedup()
    if unit-names.len()>1 and ids.len()>0{super(ids.map(n=>str(unit-names.position(x=>x==n)+1)).join(","))}
  }).join(if english{", "}else{"，"})
  let institutions(english:false)={
    let results=()
    for (i,n) in unit-names.enumerate(){
      let a=affiliations.find(u=>u.name==n and filled(u.at("name_en",default:"")))
      let v=if english{if a!=none{a.name_en}}else{n}
      if filled(v){results.push(if unit-names.len()>1{[#(i+1). #v]}else{v})}
    }
    results.join(if english{"; "}else{"；"})
  }
  let head(english:false,primary:false)={
    let title=if english{field("title_en")}else{meta.title}
    let summary=if english{part("abstract-en")}else{part("abstract")}
    let keywords=if english{meta.keywords_en_list}else{meta.keywords_list}
    let font=if english{latin-serif.slice(0,3)+zh-serif}else{zh-serif}
    if filled(title) or (primary and filled(meta.title)){
      row(if filled(title){title}else{meta.title},size:if primary{18pt}else{15pt},font:if english{font}else{zh-strong},weight:if english{"bold"}else{"regular"},alignment:center,gap:9pt,keep:true)
    }
    if authors.len()>0{
      row(names(english:english),size:12pt,font:if english{font}else{zh-kai},alignment:center,keep:true)
      if filled(institutions(english:english)){row([( #institutions(english:english) )],font:font,size:9.5pt,alignment:center,gap:8pt,keep:filled(summary) or keywords.len()>0)}
    }
    if filled(summary){row([#strong[ #if english{[Abstract: ]}else{[摘　要：]}]#summary],font:font,keep:keywords.len()>0)}
    if keywords.len()>0{row([#strong[#if english{[Keywords: ]}else{[关键词：]}]#keywords.join(if english{"; "}else{"；"})],font:font)}
  }
  head(english:en,primary:true)
  let notes=if meta.is_blind{()}else{
    (("funding",if en{"Funding: "}else{"基金项目："}),("author_bio",if en{"First author: "}else{"第一作者简介："}),("corresponding_info",if en{"Correspondence: "}else{"通信作者："}),("contact_address",if en{"Contact: "}else{"联系信息："})).filter(x=>filled(field(x.first())))
  }
  if notes.len()>0{
    let footer=block(width:100%,{
      set text(font:if en{latin-serif.slice(0,3)+zh-serif}else{zh-serif},size:9pt)
      set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt,justify:false)
      line(length:30%,stroke:.5pt)
      for (k,v) in notes{[#strong[#v]#field(k)];parbreak()}
    })
    context{if measure(footer,width:160mm).height < 55mm{place(bottom,float:true,clearance:8pt,footer)}else{footer}}
  }
  set heading(numbering:"1.1")
  show heading:set text(font:if en{latin-serif.slice(0,3)+zh-strong}else{zh-strong},size:11pt,weight:"bold")
  show heading.where(level:1):set text(size:13pt)
  show heading:set block(above:7pt,below:6pt,sticky:true)
  show heading:set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt,justify:false)
  show heading:set align(left)
  show ref:it=>if it.element!=none and it.element.func()==heading and it.element.numbering==none{link(it.target,it.element.body)}else{it}

  set figure(numbering:"1")
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:if en{[Fig.]}else{[图]})
  show figure.where(kind:table):set figure(supplement:if en{[Table]}else{[表]},gap:4pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:if en{latin-serif.slice(0,3)+zh-strong}else{zh-strong},size:9.5pt,weight:"regular")
  show figure.caption:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt,justify:false)
  show table.cell:set text(size:9.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt,justify:false)
  show:oni-figures.with(translated:if en{(image:[图],table:[表])}else{(image:[Fig.],table:[Table])},layout:p=>{
    p.words
    if p.kind==table{
      block(width:100%,sticky:true,below:7pt,align(center,p.captions))
      align(center,p.body)
    }else{
      align(center,p.body)
      align(center,p.captions)
    }
    if p.note!=none{block(width:100%,above:3pt,align(left,text(size:9pt,p.note)))}
    p.footnotes
  })
  set math.equation(numbering:"(1)",number-align:end)
  if filled(part("body")){part("body")}
  if filled(part("appendix")){render-appendix(part("appendix"), appendix-label: if en{"Appendix"}else{"附录"})}
  if not meta.is_blind and filled(part("acknowledgements")){heading(numbering:none,if en{[Acknowledgments]}else{[致谢]});part("acknowledgements")}
  if filled(part("bibliography")){
    row(if en{[References]}else{[参考文献：]},font:if en{latin-serif}else{zh-strong},weight:"bold",keep:true)
    {set par(justify:false);render-bib(part("bibliography"),size:9.5pt,leading:4pt,entry-spacing:4pt)}
  }
  let translation=if en{(filled(field("title_en")) and filled(meta.title)) or filled(part("abstract")) or meta.keywords_list.len()>0}else{filled(field("title_en")) or filled(part("abstract-en")) or meta.keywords_en_list.len()>0}
  if translation{head(english:not en)}
}
