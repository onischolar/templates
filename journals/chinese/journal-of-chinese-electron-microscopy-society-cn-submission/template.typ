#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let meta = if meta.is_blind { meta + (ai_disclosure: meta.at("ai_disclosure_blind", default: "")) } else { meta }
  let meta=if meta.is_blind{
    let result=meta
    for (field,anonymous) in (
      ("ethics","anonymous_ethics"),
      ("conflicts","anonymous_conflicts"),
    ){
      result.insert(field,meta.at(anonymous,default:""))
    }
    result
  }else{meta}
  show:oni-academic-defaults
  let english = meta.lang_code == "en"
  show:oni-figures.with(translated:(image:if english{[图]}else{[Fig.]},table:if english{[表]}else{[Table]}),layout:p=>{
    let caps=block(width:100%,sticky:p.above,above:if p.above{0pt}else{4pt},below:if p.above{5pt}else{0pt},{
      set text(font:zh-serif,size:9pt,weight:"regular")
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
      align(center,p.captions)
    })
    let note=if p.note!=none{block(width:100%,above:3pt,below:3pt,{
      set text(font:zh-serif,size:8pt)
      set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
      align(center,p.note)
    })}
    if p.above{p.words;caps;p.body;note}
    else{p.body;caps;note}
    p.footnotes
  })
  let has(v)=v not in (none,[],[ ],"",())
  let s(k)=slots.at(k,default:none)
  let f(k)=meta.at(k,default:"")
  let people=if meta.is_blind{()}else{meta.authors}
  let all=people.map(a=>a.affiliation_list).flatten()
  let names=all.map(a=>a.name).filter(has).dedup()
  let idx(u)=str(names.position(x=>x==u)+1)
  let enunit(u)=all.find(x=>x.name==u and has(x.at("name_en",default:"")))
  let authorline(en:false)=people.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:"")
    let ns=a.affiliation_list.map(x=>x.name).filter(x=>x in names and (not en or enunit(x)!=none)).dedup().map(idx)
    if has(n){[#n#if names.len()>1 and ns.len()>0{super(ns.join(","))}]}
  }).filter(has).join(if en{", "}else{"，"})
  let unitline(en:false)=names.filter(x=>not en or enunit(x)!=none).map(x=>[#if names.len()>1{[#idx(x). ]}#if en{enunit(x).name_en}else{x}])
  let mail=people.filter(a=>a.at("corresponding",default:false)).map(a=>a.at("email",default:"")).filter(has).dedup()
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(x:54pt,y:72pt),numbering:"1",number-align:center)
  set text(font:if english{latin-serif}else{zh-serif},size:10.5pt,lang:meta.lang_code,top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:12.9pt,spacing:12.9pt,justify:true)
  let row(c,size:9pt,font:zh-serif,bold:false,a:left,sticky:false,space:5.25pt)=if has(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"},top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(23.4pt-size,4pt),spacing:calc.max(23.4pt-size,4pt),justify:a==left and not bold)
      align(a,c)
    })
  }
  let info=()
  if not meta.is_blind{
    if has(f("received")){info.push([#strong[#if english{[Received: ]}else{[收稿日期：]}] #f("received")])}
    if has(f("funding")){info.push([#strong[#if english{[Funding: ]}else{[基金项目：]}] #f("funding")])}
    if has(f("author_bio")){info.push([#strong[#if english{[First author: ]}else{[第一作者简介：]}] #f("author_bio")])}
    let corr=(f("correspondence"),mail.join("；")).filter(has).join("；")
    if has(corr){info.push([#strong[#if english{[Corresponding author: ]}else{[通信作者：]}]#corr])}
  }
  show footnote.entry:set text(size:9pt,font:zh-serif)
  show footnote.entry:set par(first-line-indent:0pt,leading:8.5pt,spacing:8.5pt)
  let first-note=if info.len()>0{footnote(numbering:_=>[],{for x in info{x;parbreak()}})}
  row([#meta.title#first-note],size:22pt,font:if english{latin-serif}else{zh-serif},a:center,sticky:true,space:10pt)
  if info.len()>0{counter(footnote).update(0)}
  if has(f("subtitle")){row([——#f("subtitle")],size:14pt,a:center,sticky:true)}
  let an = if english and has(authorline(en:true)){authorline(en:true)}else{authorline()}
  row(an,size:14pt,font:if english{latin-serif}else{zh-kai},a:center,sticky:names.len()>0)
  let u=unitline(en:english)
  if english and u.len()==0{u=unitline()}
  if u.len()>0{row([(#u.join("；"))],size:10.5pt,font:if english{latin-serif}else{zh-kai},a:center,sticky:true)}
  if has(s("abstract")){
    row([#text(font:if english{latin-serif}else{zh-strong},weight:"bold")[#if english{[Abstract]}else{[摘　要]}]#h(2em)#s("abstract")],size:9pt,font:if english{latin-serif}else{zh-kai},space:4pt)
  }
  if meta.keywords_list.len()>0{
    row([#text(font:if english{latin-serif}else{zh-strong},weight:"bold")[#if english{[keywords]}else{[关键词]}]#h(2em)#meta.keywords_list.join("；")],size:9pt,font:if english{latin-serif}else{zh-kai},space:4pt)
  }
  if has(f("clc")) or has(f("document_code")){
    row([#if has(f("clc")){[#strong[#if english{[CLC number: ]}else{[中图分类号：]}]#f("clc")]}#if has(f("document_code")){h(2em);[#strong[#if english{[Document code: ]}else{[文献标识码：]}]#f("document_code")]}],size:9pt,space:4pt)
  }
  if has(f("doi")){row([#strong[DOI: ]#f("doi")],size:9pt,space:4pt)}
  set heading(numbering:"1.1")
  show heading:set text(font:if english{latin-serif}else{zh-sans},size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(font:if english{latin-serif}else{zh-sans},size:14pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:12.9pt,spacing:12.9pt,justify:false)
  show heading:set block(above:12.9pt,below:12.9pt,sticky:true)
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:if english{[Fig.]}else{[图]})
  show figure.where(kind:table):set figure(supplement:if english{[Table]}else{[表]})
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:6pt,below:6pt)
  set figure.caption(separator:h(.5em))
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",number-align:right,supplement:if english{[Eq.]}else{[式]})

  if has(s("body")){s("body")}
  let render-appendix(doc, lab: "附录", formula-label: [式], flow: x => x, heading-style: none) = {
    counter(heading).update(0)
    set heading(supplement: lab, numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { lab + " " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    })
    show heading.where(level: 1): h => if heading-style == none { h } else { context {
      let n = if h.numbering == none { [] } else { numbering(h.numbering, ..counter(heading).at(h.location())) }
      heading-style(if n == [] { h.body } else { [#n #h.body] })
    }}
    let nodes = doc.fields().at("children", default: (doc,))
    let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
    let part(content, letter) = {
      for kind in (image, table) { counter(figure.where(kind: kind)).update(0) }
      counter(math.equation).update(0)
      let num(n) = letter + str(n)
      show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: num)
      show math.equation.where(block: true): set math.equation(numbering: n => "(" + num(n) + ")", supplement: formula-label)
      flow(content)
    }
    if cuts.len() == 0 {
      heading(numbering: none)[#lab A]
      counter(heading).update((1,))
      part(doc, "A")
    } else {
      for (i, start) in cuts.enumerate() {
        let stop = cuts.at(i + 1, default: nodes.len())
        nodes.at(start)
        let prefix = if i == 0 { nodes.slice(0, start) } else { () }
        part((prefix + nodes.slice(start + 1, stop)).join(), numbering("A", i + 1))
      }
    }
  }
  if has(s("appendix")){
    render-appendix(s("appendix"),lab:if english{"Appendix"}else{"附录"},formula-label:if english{[Equation]}else{[式]})
  }
  if not meta.is_blind and has(s("acknowledgements")){row([#strong[#if english{[Acknowledgements: ]}else{[致谢：]}]#s("acknowledgements")],size:10.5pt)}
  for (field,label) in (("ai_disclosure",if english{"AI disclosure"}else{"AI使用声明"}),("ethics",if english{"Ethics declaration"}else{"伦理声明"}),("conflicts",if english{"Conflicts of interest"}else{"利益冲突"})){
    if has(f(field)){row([#strong[#label：]#f(field)],size:10.5pt)}
  }
  if has(s("bibliography")){
    row(if english{[References]}else{[参考文献：]},font:if english{latin-serif}else{zh-sans},bold:true,size:10.5pt,sticky:true)
    render-bib(s("bibliography"),size:9pt,leading:14.4pt,hanging-indent:2em)
  }
  if not english{
    row(f("title_en"),font:latin-serif,size:16pt,a:center,sticky:true)
    row(authorline(en:true),font:latin-serif,size:10.5pt,a:center,sticky:true)
    let eu=unitline(en:true)
    if eu.len()>0{row([(#eu.join("; "))],font:latin-serif,size:9pt,a:center,sticky:true)}
    if has(s("abstract-en")){
      context{
        let short=measure(s("abstract-en"),width:170mm).height < 90pt
        row([#strong[Abstract]#h(2em)#s("abstract-en")],font:latin-serif,size:9pt,sticky:short and meta.keywords_en_list.len()>0)
      }
    }
    if meta.keywords_en_list.len()>0{row([#strong[keywords]#h(2em)#meta.keywords_en_list.join("; ")],font:latin-serif,size:9pt)}
  }else{
    row(f("title_zh"),font:zh-serif,size:16pt,a:center,sticky:true)
    if has(f("title_zh")){
      row(authorline(),font:zh-kai,size:10.5pt,a:center,sticky:true)
      let cu=unitline()
      if cu.len()>0{row([(#cu.join("；"))],font:zh-kai,size:9pt,a:center)}
    }
    if has(f("abstract_zh")){row([#strong[摘　要]#h(2em)#f("abstract_zh")],font:zh-kai,size:9pt)}
    if has(f("keywords_zh")){row([#strong[关键词]#h(2em)#f("keywords_zh")],font:zh-kai,size:9pt)}
    if has(s("abstract-en")){row([#strong[Abstract]#h(2em)#s("abstract-en")],font:latin-serif,size:9pt)}
    if meta.keywords_en_list.len()>0{row([#strong[keywords]#h(2em)#meta.keywords_en_list.join("; ")],font:latin-serif,size:9pt)}
  }
  if not meta.is_blind and has(f("contact")){row([#strong[#if english{[Contact details: ]}else{[联系方式：]}]#f("contact")],size:10.5pt,space:10pt)}
}
