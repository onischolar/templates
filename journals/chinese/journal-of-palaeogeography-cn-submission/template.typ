#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default

#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures.with(translated:(image:[Fig.],table:[Table]))
  let s(k)=slots.at(k,default:none)
  let p(k)=meta.at(k,default:"")
  let has(v)=v not in (none,[],[ ],"",())
  let authors=if meta.is_blind{()}else{meta.authors}
  let all=authors.map(a=>a.affiliation_list).flatten()
  let units=all.map(u=>u.name).filter(has).dedup()
  let id(u)=str(units.position(v=>v==u)+1)
  let english(u)=all.find(v=>v.name==u and has(v.at("name_en",default:"")))
  let names(trans:false)=authors.map(a=>{
    let n=a.at(if trans{"name_en"}else{"name"},default:"")
    let ids=a.affiliation_list.map(u=>u.name).filter(v=>v in units and (not trans or english(v)!=none)).dedup().map(id)
    if has(n){[#n#if units.len()>1 and ids.len()>0{super(ids.join(","))}]}
  }).filter(has).join(if trans{", "}else{"　"})
  let addr(trans:false)=units.filter(u=>not trans or english(u)!=none).map(u=>[#if units.len()>1{[#id(u). ]}#if trans{english(u).name_en}else{u}])
  let mails=authors.filter(a=>a.at("corresponding",default:false)).map(a=>a.at("email",default:"")).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:31mm,y:25mm),numbering:"1",number-align:center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7pt,spacing:7pt,justify:true)
  let row(c,size:12pt,font:zh-serif,bold:false,a:center,sticky:false,space:6pt)=if has(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:calc.max(3pt,18pt - size),spacing:6pt,justify:a==left and not bold)
      if a==left{c}else{align(a,c)}
    })
  }
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  let fund=not meta.is_blind and (has(p("funding")) or has(p("funding_en")))
  row([#meta.title#if fund{
      footnote(numbering:_=>"*",{
        if has(p("funding")){[基金项目：#p("funding")];parbreak()}
        if has(p("funding_en")){[Funding: #p("funding_en")]}
      })
      counter(footnote).update(0)
    }],size:18pt,font:zh-strong,bold:true,sticky:true)
  if has(p("subtitle")){row([——#p("subtitle")],size:14pt,font:zh-strong,bold:true,sticky:true)}
  row(names(),font:zh-serif,sticky:units.len()>0)
  let u=addr()
  if u.len()>0{row(u.join(linebreak()),size:10.5pt,sticky:true)}
  if has(s("abstract")){row([#strong[摘要]#h(1em)#s("abstract")],size:10.5pt,a:left)}
  if meta.keywords_list.len()>0{row([#strong[关键词]#h(1em)#meta.keywords_list.join("　")],size:10.5pt,a:left)}
  if not meta.is_blind{
    if has(p("author_bio")){row([#strong[第一作者简介]#h(1em)#p("author_bio")],size:10.5pt,a:left)}
    if has(p("correspondence")) or mails.len()>0{row([#strong[通讯作者简介]#h(1em)#p("correspondence")#if mails.len()>0{[ E-mail: #mails.join("; ")]}],size:10.5pt,a:left)}
  }
  if has(p("clc")) or has(p("document_code")){row([#if has(p("clc")){[中图分类号：#p("clc")]}#if has(p("document_code")){h(2em);[文献标志码：#p("document_code")]}],size:10.5pt,a:left)}
  row(p("title_en"),size:15pt,font:latin-serif,bold:true,sticky:true)
  if has(p("subtitle_en")){row([— #p("subtitle_en")],size:12pt,font:latin-serif,bold:true,sticky:true)}
  row(names(trans:true),font:latin-serif,size:11pt,sticky:true)
  let eu=addr(trans:true)
  if eu.len()>0{row(eu.join(linebreak()),size:10.5pt,font:latin-serif,sticky:true)}
  if has(s("abstract-en")){row([#strong[Abstract]#h(1em)#s("abstract-en")],font:latin-serif,size:10.5pt,a:left,sticky:meta.keywords_en_list.len()>0)}
  if meta.keywords_en_list.len()>0{row([#strong[Keywords]#h(1em)#meta.keywords_en_list.join("; ")],font:latin-serif,size:10.5pt,a:left)}
  if not meta.is_blind{
    if has(p("author_bio_en")){row([#strong[About the first author]#h(.7em)#p("author_bio_en")],font:latin-serif,size:10.5pt,a:left)}
    if has(p("correspondence_en")){row([#strong[About the corresponding author]#h(.7em)#p("correspondence_en")],font:latin-serif,size:10.5pt,a:left)}
  }
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set align(left)
  show heading:it=>{
    let intro=it.level==1 and it.body in ([引言],[前言])
    if intro{counter(heading).update(0)}
    block(width:100%,above:6pt,below:6pt,sticky:true,[
      #if intro{[0];h(1em)}else if it.numbering!=none{counter(heading).display(it.numbering);h(1em)}
      #it.body
    ])
  }
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:6pt,below:6pt)
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set figure.caption(separator:h(.5em))
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set text(size:10.5pt,font:zh-serif)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式],number-align:right)
  if has(s("body")){s("body")}
  if not meta.is_blind and has(s("acknowledgements")){row([#strong[致谢：]#s("acknowledgements")],a:left)}
  let refs=slots.at("bib_entries",default:())
  let manual=s("bib_manual")
  if has(manual) or refs.len()>0{
    row([参考文献 (References)],font:zh-strong,bold:true,a:left,sticky:true)
    if has(manual){render-bib(manual,size:10.5pt,leading:5pt,hanging-indent:2em); parbreak()}
    if slots.at("bib_entries",default:()).any(e=>e.label!=none){
      render-bib(oni-bib-default(entries:slots.bib_entries,mode:"hanging"),size:10.5pt,leading:5pt,hanging-indent:2em)
    }else{
      {
        let ordered=refs.filter(e=>e.lang=="zh").sorted(key:e=>e.at("order",default:e.index))+refs.filter(e=>e.lang!="zh").sorted(key:e=>e.at("order",default:e.index))
        render-bib(oni-bib-default(entries:ordered,mode:"hanging"),size:10.5pt,leading:5pt,hanging-indent:2em)
      }
    }
  }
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
  if has(s("appendix")){ render-appendix(s("appendix")) }
  if not meta.is_blind{
    if has(p("author_contribution")){row([#strong[作者贡献：]#p("author_contribution")],size:10.5pt,a:left)}
    if has(p("contact")){row([#strong[联系方式：]#p("contact")],size:10.5pt,a:left)}
  }
}
