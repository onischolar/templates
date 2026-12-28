#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(continued:(none,"（续表）","（续表）"))
  show:oni-figures.with(translated:(image:[Figure],table:[Table]),layout:parts=>{
    let capfont=if parts.kind==image{latin-sans.slice(0,3)+zh-fangsong}else{latin-sans.slice(0,3)+zh-serif}
    let captions=block(width:100%,sticky:parts.above,above:if parts.above{0pt}else{4pt},below:if parts.above{4pt}else{0pt},{
      set text(font:capfont,size:10.5pt,weight:"regular")
      set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
      parts.words
      align(center,parts.captions)
    })
    if parts.above{captions;parts.body}else{parts.body;captions}
    if parts.note!=none{block(width:100%,above:3pt,align(left,text(font:zh-serif,size:9pt,parts.note)))}
    parts.footnotes
  })
  show strong:it=>it.body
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
  set page(paper:"a4",margin:(x:90pt,y:72pt),numbering:"1",number-align:center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.1pt,spacing:5.1pt,justify:true)
  let row(c,size:9pt,font:zh-serif,bold:false,a:left,sticky:false,space:6pt)=if has(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:calc.max(3pt,18pt - size),spacing:6pt,justify:a==left and not bold)
      if a==left{c}else{align(a,c)}
    })
  }
  set footnote(numbering:n=>if n<=20{str.from-unicode(0x245f+n)}else{numbering("（1）",n)})
  show footnote.entry:set text(font:zh-serif,size:9pt,weight:"regular")
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  row(meta.title,size:22pt,font:zh-serif,a:center,sticky:true)
  if has(p("subtitle")){row([——#p("subtitle")],size:12pt,font:zh-serif,a:center,sticky:true)}
  row(names(),font:zh-serif,a:center,sticky:units.len()>0)
  let u=addr()
  if u.len()>0{row([(#u.join("；"))],size:9pt,a:center,sticky:true)}
  if not meta.is_blind and (has(p("received")) or has(p("funding")) or has(p("author_bio")) or has(p("correspondence")) or mails.len()>0){
    footnote(numbering:_=>[],{
      if has(p("received")){[#text(font:zh-sans)[收稿日期：]#p("received")];parbreak()}
      if has(p("funding")){[#text(font:zh-sans)[基金项目：]#p("funding")];parbreak()}
      if has(p("author_bio")){[#text(font:zh-sans)[作者简介：]#p("author_bio")];parbreak()}
      if has(p("correspondence")) or mails.len()>0{[#text(font:zh-sans)[通信作者：]#p("correspondence")#if mails.len()>0{[ E-mail: #mails.join("; ")]}]}
    })
    counter(footnote).update(0)
  }
  if has(s("abstract")){row([#text(font:zh-sans)[摘要：]#s("abstract")],size:9pt)}
  if meta.keywords_list.len()>0{row([#text(font:zh-sans)[关键词：]#meta.keywords_list.join("；")],size:9pt)}
  set heading(numbering:(..nums)=>{
    let ns=nums.pos()
    if ns.len()>=4{numbering("（1）",ns.last())}
    else{((ns.first()-1,)+ns.slice(1)).map(str).join(".")}
  })
  show heading:set text(font:zh-serif,size:10.5pt,weight:"regular")
  show heading.where(level:1):set text(font:zh-sans,size:16pt,weight:"regular")
  show heading.where(level:2):set text(font:zh-kai,size:10.5pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:5.1pt,spacing:5.1pt,justify:false)
  show heading:it=>block(width:100%,above:5.1pt,below:5.1pt,sticky:true,align(left,[
    #if it.numbering!=none{counter(heading).display(it.numbering);h(1em)}
    #it.body
  ]))
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:6pt,below:6pt)
  show figure.caption:set text(size:10.5pt,weight:"regular")
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set figure.caption(separator:h(.5em))
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set text(size:9pt,font:latin-sans.slice(0,3)+zh-serif,weight:"regular")
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式],number-align:right)
  if has(s("body")){s("body")}
  if not meta.is_blind and has(s("acknowledgements")){row([#text(font:zh-sans)[致谢：]#s("acknowledgements")],size:10.5pt)}
  if has(s("bibliography")) or has(s("bib_manual")){
    row([参考文献：],font:zh-sans,sticky:true)
    render-bib(s("bibliography"),size:9pt,leading:5pt,hanging-indent:2em)
  }
  row(p("title_en"),size:14pt,font:latin-serif,a:center,sticky:true)
  if has(p("subtitle_en")){row([— #p("subtitle_en")],size:12pt,font:latin-serif,a:center,sticky:true)}
  row(names(trans:true),font:latin-serif,size:9pt,a:center,sticky:true)
  let eu=addr(trans:true)
  if eu.len()>0{row([(#eu.join("; "))],size:9pt,font:latin-serif,a:center,sticky:true)}
  if has(s("abstract-en")){row([#text(weight:"regular")[Abstract: ]#s("abstract-en")],font:latin-serif,size:9pt,sticky:meta.keywords_en_list.len()>0)}
  if meta.keywords_en_list.len()>0{row([#text(weight:"regular")[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif,size:9pt)}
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
    if has(p("author_contribution")){row([#text(font:zh-sans)[作者贡献：]#p("author_contribution")],size:10.5pt)}
    if has(p("contact")){row([#text(font:zh-sans)[联系方式：]#p("contact")],size:10.5pt)}
  }
}
