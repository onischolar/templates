#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults.with(continued:(i,last)=>if i==0{none}else{block({[（续）];v(4pt)})},repeat-caption:true)
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  show: oni-caption-en-above
  let has(x)=x not in (none,"",[])
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let people=if meta.is_blind{()}else{meta.authors}
  let units=people.map(a=>a.at("affiliation_list",default:())).flatten()
  let names=units.map(u=>u.name).filter(has).dedup()
  let en-unit(n)=units.find(u=>u.name==n and has(u.at("name_en",default:"")))
  let authors(en:false)=people.map(a=>{
    let name=if en{a.at("name_en",default:"")}else{a.name}
    if en and not has(name) and a.name.match(regex("^\\p{Latin}[\\p{Latin} .'’-]+$"))!=none{name=a.name}
    let ix=a.at("affiliation_list",default:()).map(u=>names.position(n=>n==u.name)).filter(i=>i!=none).map(i=>str(i+1)).dedup()
    if has(name){[#name#if names.len()>1 and ix.len()>0{super(ix.join(","))}#if a.at("corresponding",default:false){super("*")}]}
  }).filter(has).join(if en{[, ]}else{[　]})
  let addr(en:false)=names.enumerate().filter(((i,n))=>not en or en-unit(n)!=none).map(((i,n))=>{
    let v=if en{en-unit(n).name_en}else{n}
    if names.len()>1{[#(i+1). #v]}else{v}
  }).join(if en{[; ]}else{[；]})
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(x:20mm,top:25mm,bottom:23mm),columns:2,numbering:"1",number-align:center+bottom)
  set columns(gutter:21pt)
  set text(font:zh-serif,size:10pt,lang:"zh",top-edge:10pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.25pt,spacing:5.25pt,justify:true)
  let row(c,face:zh-serif,size:10.5pt,weight:"regular",pos:left,space:4pt,sticky:false)=if has(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:face,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:pos==left)
      align(pos,c)
    })
  }
  let front=block(width:100%,inset:(x:0mm),{
    row(meta.title,face:zh-strong,size:18pt,weight:"regular",pos:left,space:8pt)
    if people.len()>0{row(authors(),face:zh-fangsong,size:12pt,pos:left,space:8pt)}
    if names.len()>0{row(addr(),face:zh-serif,size:8pt,pos:left)}
    if has(s("graphical_abstract")){set figure(numbering:none);s("graphical_abstract")}
    if has(s("abstract")){row([#text(font:zh-strong,weight:"bold")[摘要：]#s("abstract")],face:zh-serif,size:9pt)}
    if meta.keywords_list.len()>0{row([#text(font:zh-strong,weight:"bold")[关键词：]#meta.keywords_list.join("；")],face:zh-serif,size:9pt)}
    if has(m("clc")){row([中图分类号：#m("clc")],size:9pt)}
    if has(m("title_en")) or has(s("abstract-en")){row([The English title and abstract appear at the end of the paper.],face:latin-serif,size:8pt)}
  })
  context {
    if measure(front,width:170mm).height < 175mm{place(top,scope:"parent",float:true,clearance:8pt,front)}
    else{
      set page(columns:1)
      front
      pagebreak(weak:true)
    }
  }
  let notices=if people.len()>0{(
    if has(m("funding")){[基金项目：#m("funding")]},
            ..people.filter(a=>has(a.at("email",default:""))).map(a=>[#a.name Email: #a.email]),
  ).filter(has)}else{()}
  let footer-notes=block(width:100%,{
    set text(font:zh-serif,size:8pt,top-edge:8pt,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    line(length:45%,stroke:.4pt)
    for n in notices {n;parbreak()}
  })
  if notices.len()>0{context{if measure(footer-notes,width:170mm).height < 76pt {place(bottom,scope:"parent",float:true,clearance:6pt,footer-notes)}}}
  let body=s("body")
  set heading(numbering:"1.1.1")
  show heading:set text(font:zh-strong,size:11pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:6pt,below:5.25pt,sticky:true)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set figure(numbering:"1",gap:4pt)
  show figure:set block(above:5.25pt,below:5.25pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:latin-sans.slice(0,3)+zh-kai,size:9pt,weight:"regular")
  show figure.caption:c=>block(width:100%,sticky:c.position==top,{
    set text(font:latin-sans.slice(0,3)+zh-kai,size:9pt,weight:"regular")
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    align(center,c)
    if c.position==top{v(4pt)}
  })
  set table(align:center+top)
  show table.cell:set text(size:8pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  body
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
  if people.len()>0 and has(s("acknowledgements")){heading(numbering:none)[致谢];s("acknowledgements")}
  if people.len()>0 and has(m("author_contributions")){row([作者贡献],face:zh-strong,weight:"bold",sticky:true);row(m("author_contributions"),size:9pt)}
  if not meta.is_blind and has(m("conflict_of_interest")){row([利益冲突],face:zh-strong,weight:"bold",sticky:true);row(m("conflict_of_interest"),size:9pt)}
  let refs=if has(s("bibliography")){s("bibliography")}else{s("bib_manual")}
  if has(refs){
    row([参考文献],face:zh-strong,size:10.5pt,weight:"bold",pos:left,space:6pt,sticky:true)
    set par(first-line-indent:0pt,justify:false)
    render-bib(refs,size:7.5pt,leading:4pt,entry-spacing:4pt)
  }
  if notices.len()>0{context{if measure(footer-notes,width:170mm).height >= 76pt {for n in notices{row(n,size:9pt)}}}}

  if not meta.is_blind and (has(m("author_bio")) or has(m("corresponding_bio"))) {
    row([作者简介],face:zh-strong,weight:"bold",sticky:true)
    if has(m("author_bio")){row(m("author_bio"),size:8pt)}
    if has(m("corresponding_bio")){row([【通信作者】#m("corresponding_bio")],size:8pt)}
  }
  if has(m("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0 or (not meta.is_blind and has(m("correspondence_en"))) {
    set page(columns:1)
    row(m("title_en"),face:latin-serif,size:20pt,weight:"bold",pos:center,space:8pt,sticky:true)
    if has(authors(en:true)){row(authors(en:true),face:latin-serif,size:12pt,pos:center)}
    if has(addr(en:true)){row(addr(en:true),face:latin-serif,size:8pt,pos:center)}
    if has(s("abstract-en")){
      row([Abstract],face:latin-sans,size:9pt,weight:"bold",sticky:true)
      row(s("abstract-en"),face:latin-serif,size:9pt)
    }
    if meta.keywords_en_list.len()>0{row([#text(font:latin-sans,weight:"bold")[Keywords:] #meta.keywords_en_list.join("; ")],face:latin-serif,size:9pt)}
    if people.len()>0 and has(m("funding_en")){row([Foundation item: #m("funding_en")],face:latin-sans,size:7.5pt)}
    if not meta.is_blind and has(m("correspondence_en")){row([Correspondence: #m("correspondence_en")],face:latin-sans,size:7.5pt)}
  }
}
