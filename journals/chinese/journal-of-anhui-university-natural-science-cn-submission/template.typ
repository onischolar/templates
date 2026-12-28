#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:))={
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
  show:oni-academic-defaults
  let valid(x)=x not in (none,"",[],[ ])
  let attr(k)=meta.at(k,default:"")
  let item(k)=slots.at(k,default:none)
  let english=attr("manuscript_language")=="en"
  let authors=if meta.is_blind{()}else{meta.authors}
  let orgs=authors.map(a=>a.at("affiliation_list",default:())).flatten()
  let org-names=orgs.map(a=>a.name).filter(valid).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:if english{latin-serif.slice(0,3)+zh-serif}else{zh-serif},size:11pt,lang:if english{"en"}else{"zh"},top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.5pt,spacing:5.5pt,justify:true)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  let row(c,size:10.5pt,font:zh-serif,weight:"regular",position:left,after:5pt,keep:false)=block(width:100%,sticky:keep,below:after,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:position==left)
    align(position,c)
  })
  let names(en:false)=authors.map(a=>{
    let e=a.at("name_en",default:"")
    if en and valid(e){e}else{a.name}
    let ids=a.at("affiliation_list",default:()).map(x=>x.name).filter(x=>x in org-names).dedup()
    if org-names.len() > 1 and ids.len() > 0{super(ids.map(x=>str(org-names.position(y=>x==y)+1)).join(","))}
    if a.at("corresponding",default:false){super("*")}
  }).join(if en{", "}else{"　"})
  let units(en:false)={
    let result=()
    for (i,n) in org-names.enumerate(){
      let o=orgs.find(x=>x.name==n and valid(x.at("name_en",default:"")))
      let value=if en{if o!=none{o.name_en}}else{n}
      if valid(value){result.push(if org-names.len() > 1{[#(i+1). #value]}else{value})}
    }
    result.join(if en{"; "}else{"；"})
  }
  let head(en:false,primary:false)={
    let title=if en{attr("title_en")}else{meta.title}
    let abstract=if en{item("abstract-en")}else{item("abstract")}
    let keywords=if en{meta.keywords_en_list}else{meta.keywords_list}
    let standard=if en{latin-serif.slice(0,3)+zh-serif}else{zh-serif}
    if valid(title) or (primary and valid(meta.title)){
      row(if valid(title){title}else{meta.title},font:if en{standard}else{zh-strong},size:if primary{19pt}else{15pt},weight:if en{"bold"}else{"regular"},position:center,after:8pt,keep:true)
    }
    if authors.len() > 0{
      row(names(en:en),font:if en{standard}else{zh-kai},size:12pt,position:center,keep:true)
      if valid(units(en:en)){row([( #units(en:en) )],font:standard,size:9.5pt,position:center,keep:valid(abstract))}
    }
    if valid(abstract){row([#strong[#if en{[Abstract: ]}else{[摘　要：]}]#abstract],font:standard,keep:keywords.len()>0)}
    if keywords.len() > 0{row([#strong[#if en{[Keywords: ]}else{[关键词：]}]#keywords.join(if en{"; "}else{"；"})],font:standard)}
  }
  let metadata=if meta.is_blind{()}else{
    (("received_date",if english{"Received: "}else{"收稿日期："}),("funding",if english{"Funding: "}else{"基金项目："}),("author_bio",if english{"First author: "}else{"第一作者简介："}),("corresponding_info",if english{"Correspondence: "}else{"通信作者："}),("contact_address",if english{"Contact: "}else{"联系信息："})).filter(a=>valid(attr(a.first())))
  }
  let notes=block(width:100%,{
      set text(font:if english{latin-serif.slice(0,3)+zh-serif}else{zh-serif},size:9pt)
      set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt,justify:false)
      line(length:30%,stroke:.5pt)
      for (key,label) in metadata{[#strong[#label]#attr(key)];parbreak()}
  })
  if metadata.len() > 0{
    context{if measure(notes,width:160mm).height < 55mm{place(bottom,float:true,clearance:8pt,notes)}}
  }
  head(en:english,primary:true)
  let labels=()
  for (k,l) in (("clc",if english{"CLC number: "}else{"中图分类号："}),("document_code",if english{"Document code: "}else{"文献标志码："})){
    if valid(attr(k)){labels.push([#strong[#l]#attr(k)])}
  }
  if labels.len() > 0{row(labels.join(h(1.5em)),size:9pt)}
  let translation=if english{(valid(attr("title_en")) and valid(meta.title)) or valid(item("abstract")) or meta.keywords_list.len() > 0}else{valid(attr("title_en")) or valid(item("abstract-en")) or meta.keywords_en_list.len() > 0}
  if translation{head(en:not english)}
  if metadata.len() > 0{
    context{if measure(notes,width:160mm).height >= 55mm{notes}}
  }
  set heading(numbering:"1.1")
  show heading:set text(font:if english{latin-serif.slice(0,3)+zh-strong}else{zh-strong},size:11pt,weight:"regular")
  show heading.where(level:1):set text(size:13pt,weight:"bold")
  show heading:set align(left)
  show heading:set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt,justify:false)
  show heading:set block(above:7pt,below:6pt,sticky:true)
  show ref:it=>if it.element!=none and it.element.func()==heading and it.element.numbering==none{link(it.target,it.element.body)}else{it}
  set figure(numbering:"1")
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:if english{[Fig.]}else{[图]})
  show figure.where(kind:table):set figure(supplement:if english{[Table]}else{[表]},gap:4pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:if english{latin-serif.slice(0,3)+zh-serif}else{zh-serif},size:9.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt,justify:false)
  show table.cell:set text(size:9.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt,justify:false)
  show:oni-figures.with(translated:if english{(image:[图],table:[表])}else{(image:[Fig.],table:[Tab.])},layout:p=>{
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
  if valid(item("body")){item("body")}
  if valid(item("appendix")){render-appendix(item("appendix"), appendix-label: if english{"Appendix"}else{"附录"})}
  if not meta.is_blind and valid(item("acknowledgements")){heading(numbering:none,if english{[Acknowledgements]}else{[致谢]});item("acknowledgements")}
  if valid(item("bibliography")){
    row(if english{[References]}else{[参考文献：]},font:if english{latin-serif}else{zh-strong},weight:"bold",keep:true)
    {set par(justify:false);render-bib(item("bibliography"),size:9.5pt,leading:4pt,entry-spacing:4pt)}
  }
}
