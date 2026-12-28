#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta:(:), slots:(:))={
  show:oni-academic-defaults
  show:oni-figures.with(translated:(image:[Fig.],table:[Table]),layout:p=>{
    let captions=block(width:100%,sticky:p.above,below:if p.above{4pt}else{0pt},{p.words;p.captions})
    if p.above{captions;p.body}else{p.body}
    if p.note!=none{block(width:100%,above:3pt,align(if p.above{left}else{center},text(font:zh-serif,size:7.5pt,p.note)))}
    if not p.above{captions}
    p.footnotes
  })
  let p(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let yes(x)=x not in (none,"",[],[ ],())
  let names=if meta.is_blind{()}else{meta.authors}
  let all=names.map(a=>a.affiliation_list).flatten()
  let units=all.map(u=>u.name).filter(yes).dedup()
  let en-unit(u)=all.find(x=>x.name==u and yes(x.at("name_en",default:none)))
  let author-list(en:false)=names.map(a=>{
    let name=a.at(if en{"name_en"}else{"name"},default:none)
    let ids=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not en or en-unit(u)!=none)).dedup().map(u=>str(units.position(v=>v==u)+1))
    if yes(name){[#name#if units.len()>1 and ids.len()>0{super(ids.join(","))}]}
  }).filter(yes).join(if en{", "}else{"，"})
  let unit-list(en:false)=units.enumerate().filter(((i,u))=>not en or en-unit(u)!=none).map(((i,u))=>[#if units.len()>1{str(i+1)+". "}#if en{en-unit(u).name_en}else{u}]).join(if en{"; "}else{"；"})
  set document(title:meta.title,author:names.map(a=>a.name))
  set page(paper:"a4",margin:(left:90pt,right:90pt,top:72pt,bottom:65.9pt),numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(leading:5.25pt,spacing:5.25pt,first-line-indent:(amount:2em,all:true),justify:true)
  let line(c,size:10.5pt,font:zh-serif,weight:"regular",style:"normal",a:left,sticky:false,space:5.25pt)=if yes(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:weight,style:style)
      set par(leading:.5em,spacing:.5em,first-line-indent:0pt,justify:a==left)
      if a==left{c}else{align(a,c)}
    })
  }
  if not meta.is_blind and yes(p("phone")){line([联系电话：#p("phone")],size:7.5pt,space:0pt)}
  show footnote.entry:set text(font:zh-serif,size:7.5pt)
  show footnote.entry:set par(leading:3.75pt,spacing:3.75pt,first-line-indent:0pt)
  let notes=()
  if not meta.is_blind{
    if yes(p("received")) or yes(p("revised")){notes.push([#if yes(p("received")){[收稿日期：#p("received")]}#if yes(p("revised")){if yes(p("received")){h(2em)};[修回日期：#p("revised")]}])}
    if yes(p("funding")){notes.push([基金项目：#p("funding")])}
    if yes(p("author_bio")){notes.push([第一作者：#p("author_bio")])}
    if yes(p("correspondence")){notes.push([通信作者：#p("correspondence")])}
  }
  line([#meta.title#if notes.len()>0{footnote(numbering:_=>[],notes.join(linebreak()))}],size:18pt,font:zh-strong,weight:"bold",a:center,sticky:true,space:9pt)
  if notes.len()>0{counter(footnote).update(0)}
  line(author-list(),font:zh-fangsong,size:14pt,a:center,sticky:true)
  if units.len()>0{line([（#unit-list()）],size:7.5pt,a:center,sticky:true)}
  if yes(s("abstract")){line([#text(font:zh-strong,weight:"bold")[摘　要：]#s("abstract")])}
  if meta.keywords_list.len()>0{line([#text(font:zh-strong,weight:"bold")[关键词：]#text(font:zh-kai,meta.keywords_list.join("；"))])}
  let metadata-fields=(("clc",[中图分类号：]),("document_code",[文献标志码：]),("article_number",[文章编号：]))
  let available=metadata-fields.filter(((k,label))=>yes(p(k)))
  if available.len()>0{line(available.map(((k,label))=>[#label#p(k)]).join(h(2em)),font:zh-strong)}
  line(p("title_en"),font:latin-serif,size:12pt,a:center,sticky:true,space:10.5pt)
  line(author-list(en:true),font:latin-serif,weight:"bold",a:center,sticky:true)
  if units.any(u=>en-unit(u)!=none){line([(#unit-list(en:true))],font:latin-serif,size:7.5pt,style:"italic",a:center,sticky:true)}
  if yes(s("abstract-en")){line([#strong[Abstract: ]#s("abstract-en")],font:latin-serif)}
  if meta.keywords_en_list.len()>0{line([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  set heading(numbering:"1.1",supplement:[节])
  show heading:set text(font:zh-kai,size:10.5pt,weight:"regular")
  show heading.where(level:1):set text(font:zh-fangsong,size:14pt)
  show heading.where(level:2):set text(font:zh-strong,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show heading:set block(sticky:true,above:5.25pt,below:5.25pt)
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(1em))
  show figure.caption:set text(font:zh-strong,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:5.25pt,below:5.25pt)
  set table(align:center+horizon,inset:(x:4pt,top:3pt,bottom:6pt))
  show table.cell:set text(font:zh-serif,size:7.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:3.75pt,spacing:3.75pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式],number-align:right)
  s("body")
  if not meta.is_blind and yes(s("acknowledgements")){line([#strong[致谢：]#s("acknowledgements")])}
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
  if yes(s("appendix")){ render-appendix(s("appendix")) }
  if yes(s("bibliography")) or yes(s("bib_manual")){
    line([参考文献],font:zh-strong,weight:"bold",sticky:true)
    {
      set text(size:7.5pt)
      set par(first-line-indent:0pt,leading:3.75pt,spacing:3.75pt,justify:false)
      let manual=s("bib_manual")
      if manual!=none{manual}
      oni-bib-default(mode:"grid",entries:slots.bib_entries,leading:3.75pt)
    }
  }
  if not meta.is_blind and yes(p("author_contribution")){line([作者贡献声明：],font:zh-strong,weight:"bold",sticky:true);line(p("author_contribution"))}
}
