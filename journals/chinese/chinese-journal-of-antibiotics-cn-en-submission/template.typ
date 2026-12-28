#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let en=meta.lang_code=="en"
  show:oni-figures.with(translated:if en{(image:[图],table:[表])}else{(image:[Fig.],table:[Tab.])})
  let slot(k)=slots.at(k,default:none)
  let param(k)=meta.at(k,default:"")
  let has(v)=v not in (none,[],[ ],"",())
  let authors=if meta.is_blind{()}else{meta.authors}
  let aff=authors.map(a=>a.affiliation_list).flatten()
  let units=aff.map(u=>u.name).filter(has).dedup()
  let index(u)=str(units.position(v=>v==u)+1)
  let english(u)=aff.find(v=>v.name==u and has(v.at("name_en",default:"")))
  let names(trans:false)=authors.map(a=>{
    let name=a.at(if trans{"name_en"}else{"name"},default:"")
    if en and trans and not has(name){name=a.name}
    let ids=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not trans or en or english(u)!=none)).dedup().map(index)
    if has(name){[#name#if units.len()>1 and ids.len()>0{super(ids.join(","))}]}
  }).filter(has).join(if trans{", "}else{"，"})
  let addresses(trans:false)=units.filter(u=>not trans or en or english(u)!=none).map(u=>[
    #if units.len()>1{[#index(u) ]}
    #if trans and english(u)!=none{english(u).name_en}else{u}
  ]).join(if trans{"; "}else{"；"})
  let emails=authors.filter(a=>a.at("corresponding",default:false)).map(a=>a.at("email",default:"")).filter(has).dedup()
  let bodyfont=if en{latin-serif}else{zh-serif}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center)
  set text(font:bodyfont,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let line(c,size:12pt,font:bodyfont,bold:false,a:left,space:6pt,sticky:false)=if has(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:size/2,spacing:size/2,justify:a==left)
      align(a,c)
    })
  }
  line(meta.title,size:18pt,font:if en{latin-serif}else{zh-strong},bold:true,a:center,sticky:true)
  line(names(trans:en),a:center,sticky:true)
  if units.len()>0{line([#if en{[(#addresses(trans:true))]}else{[（#addresses()）]}],size:10.5pt,a:center,sticky:true)}
  show footnote.entry:set text(font:bodyfont,size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt)
  if not meta.is_blind and ((param("received"),param("revised"),param("funding"),param("author_bio"),param("correspondence")).any(has) or emails.len()>0){
    footnote(numbering:_=>[],{
      set par(first-line-indent:0pt)
      if has(param("received")){[#if en{[Received: ]}else{[收稿日期：]}#param("received")];parbreak()}
      if has(param("revised")){[#if en{[Revised: ]}else{[修订日期：]}#param("revised")];parbreak()}
      if has(param("funding")){[#if en{[Funding: ]}else{[基金项目：]}#param("funding")];parbreak()}
      if has(param("author_bio")){[#if en{[First author: ]}else{[作者简介：]}#param("author_bio")];parbreak()}
      if has(param("correspondence")) or emails.len()>0{[#if en{[Corresponding author: ]}else{[通信作者：]}#param("correspondence")#if emails.len()>0{h(.5em);[E-mail: #emails.join("; ")]}]}
    })
    counter(footnote).update(0)
  }
  let primary=slot("abstract")
  let explicit-en=slot("abstract-en")
  let abstract-en=if en and not has(explicit-en){primary}else{explicit-en}
  let abstract-zh=if en and not has(explicit-en){none}else{primary}
  let keywords-en=if en and meta.keywords_en_list.len()==0{meta.keywords_list}else{meta.keywords_en_list}
  let keywords-zh=if en and meta.keywords_en_list.len()==0{()}else{meta.keywords_list}
  let cn-abstract()={
    if has(abstract-zh){line([#strong[摘要：]#abstract-zh],font:zh-serif)}
    if keywords-zh.len()>0{line([#strong[关键词：]#keywords-zh.join("；")],font:zh-serif)}
  }
  let en-abstract()={
    if has(abstract-en){line([#strong[Abstract ]#abstract-en],font:latin-serif)}
    if keywords-en.len()>0{line([#strong[Keywords: ]#keywords-en.join("; ")],font:latin-serif)}
  }
  let fields=(if has(param("clc")){[#if en{[CLC: ]}else{[中图分类号：]}#param("clc")]},if has(param("document_code")){[#if en{[Document code: ]}else{[文献标志码：]}#param("document_code")]}).filter(has)
  if en{
    en-abstract()
    if fields.len()>0{line(fields.join(h(1.5em)),size:10.5pt)}
    if has(param("title_zh")){
      line(param("title_zh"),size:15pt,font:zh-strong,bold:true,a:center,sticky:true)
      if authors.any(a=>has(a.at("name_en",default:"")) and a.name!=a.name_en){
        line(names(),font:zh-serif,a:center,sticky:true)
        if has(addresses()){line([（#addresses()）],size:10.5pt,font:zh-serif,a:center,sticky:true)}
      }
      cn-abstract()
    }
  }else{
    cn-abstract()
    if fields.len()>0{line(fields.join(h(1.5em)),size:10.5pt)}
    line(param("title_en"),size:15pt,font:latin-serif,bold:true,a:center,sticky:true)
    if has(param("title_en")){
      line(names(trans:true),font:latin-serif,a:center,sticky:true)
      if has(addresses(trans:true)){line([(#addresses(trans:true))],size:10.5pt,font:latin-serif,a:center,sticky:true)}
    }
    en-abstract()
  }
  set heading(numbering:"1.1")
  show heading:set text(font:if en{latin-serif}else{zh-strong},weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:2):set text(size:12pt)
  show heading.where(level:3):set text(size:12pt)
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:it=>{
    if it.level==1 and it.body in ([引言],[前言],[Introduction]){
      block(width:100%,above:8pt,below:6pt,sticky:true,it.body)
      counter(heading).update(0)
    }else{
      block(width:100%,above:8pt,below:6pt,sticky:true,[#if it.numbering!=none{counter(heading).display(it.numbering);h(1em)}#it.body])
    }
  }
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:if en{[Fig.]}else{[图]})
  show figure.where(kind:table):set figure(supplement:if en{[Tab.]}else{[表]})
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:6pt,below:6pt)
  show figure.caption:set text(size:10.5pt,font:bodyfont)
  show figure.caption:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  set figure.caption(separator:h(.5em))
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set text(font:bodyfont,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  set math.equation(numbering:"(1)",supplement:if en{[Eq.]}else{[式]},number-align:right)
  if has(slot("body")){slot("body")}
  let render-appendix(doc) = {
    counter(heading).update(0)
    set heading(supplement: [附录], numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    })
    let nodes = doc.fields().at("children", default: (doc,))
    let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
    let part(content, letter) = {
      for kind in (image, table) { counter(figure.where(kind: kind)).update(0) }
      counter(math.equation).update(0)
      let num(n) = letter + str(n)
      show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      content
    }
    if cuts.len() == 0 {
      heading(numbering: none)[附录 A]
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
  if has(slot("appendix")){ render-appendix(slot("appendix")) }
  if not meta.is_blind and has(slot("acknowledgements")){heading(numbering:none)[#if en{[Acknowledgements]}else{[致谢]}];slot("acknowledgements")}
  if has(slot("bibliography")) or has(slot("bib_manual")){
    heading(numbering:none)[#if en{[References]}else{[参考文献]}]
    if has(slot("bibliography")){render-bib(slot("bibliography"),size:10.5pt,leading:5.25pt,hanging-indent:2em)}
    else{render-bib(slot("bib_manual"),size:10.5pt,leading:5.25pt,hanging-indent:2em)}
  }
}
