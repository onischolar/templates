#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults.with(continued:(i,last)=>if i==0 {none}else{block({[（续）];v(4pt)})},repeat-caption:true)
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[])
  let authors=if meta.is_blind{()}else{meta.authors}
  let mark(n)=if n<=50{numbering("①",n)}else{[(#n)]}
  let target(n)=label("gsxz-note-"+str(n))
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(left:26mm,right:26mm,top:25mm,bottom:25mm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7pt,spacing:7pt,justify:true)
  set footnote(numbering:mark)
  set footnote.entry(separator:[],clearance:0pt,gap:0pt)
  show footnote.entry:_=>[]
  show footnote:f=>context {
    let n=counter(footnote).at(f.location()).first()
    super(link(target(n),mark(n)))
  }
  let front(c,face:zh-serif,size:12pt,weight:"regular",pos:left,above:5pt,below:5pt,sticky:false)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:face,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:pos==left)
      align(pos,c)
    })
  }
  front(meta.title,face:zh-strong,size:20pt,weight:"bold",pos:center,below:12pt,sticky:true)
  if authors.len()>0{
    front(authors.map(a=>a.name).join("　"),size:13pt,pos:center,sticky:true)
    let units=authors.map(a=>a.at("affiliation_list",default:()).map(u=>u.name).filter(has)).flatten().dedup()
    if units.len()>0{front([（#units.join("；")）],size:10.5pt,pos:center)}
  }
  if has(s("abstract")){front([#strong[摘要：]#s("abstract")],face:zh-kai,size:11pt)}
  if meta.keywords_list.len()>0{front([#strong[关键词：]#meta.keywords_list.join("；")],face:zh-kai,size:11pt)}
  if authors.len()>0{
    if has(m("funding")){front([基金项目：#m("funding")],size:10.5pt)}
    if has(m("author_bio")){front([作者简介：#m("author_bio")],size:10.5pt)}
    if has(m("contact")){front([通信信息：#m("contact")],size:10.5pt)}
    let mails=authors.filter(a=>has(a.at("email",default:""))).map(a=>[#a.name：#a.email])
    if mails.len()>0{front([电子邮箱：#mails.join("；")],size:10.5pt)}
  }
  if has(m("title_en")){front(m("title_en"),face:latin-serif,size:15pt,weight:"bold",pos:center,sticky:true)}
  if authors.len()>0{
    let names=authors.map(a=>a.at("name_en",default:"")).filter(has)
    if names.len()>0{front(names.join(", "),face:latin-serif,size:11pt,pos:center,sticky:true)}
    let units=authors.map(a=>a.at("affiliation_list",default:()).map(u=>u.at("name_en",default:"")).filter(has)).flatten().dedup()
    if units.len()>0{front(units.join("; "),face:latin-serif,size:10pt,pos:center)}
  }
  if has(s("abstract-en")){front([#strong[Abstract:] #s("abstract-en")],face:latin-serif,size:11pt)}
  if meta.keywords_en_list.len()>0{front([#strong[Keywords:] #meta.keywords_en_list.join("; ")],face:latin-serif,size:11pt,below:10pt)}
  set heading(numbering:(..v)=>{
    let ns=v.pos()
    numbering(("一、","（一）","1、","（1）","①").at(calc.min(ns.len()-1,4)),ns.last())
  })
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:1):set align(center)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:7pt,below:7pt,sticky:true)
  set figure(numbering:"1",gap:4pt)
  show figure:set block(above:7pt,below:7pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:c=>block(width:100%,sticky:c.position==top,{
    set text(font:zh-strong,size:10.5pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    align(center,c)
    if c.position==top{v(4pt)}
  })
  set table(align:center+top)
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  s("body")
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
  if authors.len()>0 and has(s("acknowledgements")){front([致谢：#s("acknowledgements")],size:11pt)}
  context {
    let notes=query(footnote)
    if notes.len()>0 or has(s("notes")){
      front([注释：],weight:"bold",size:11pt,sticky:true)
      set text(size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:5pt,spacing:5pt,hanging-indent:1.5em)
      for f in notes{
        let n=counter(footnote).at(f.location()).first()
        [#mark(n)#target(n) #f.body]
        parbreak()
      }
      if has(s("notes")){s("notes")}
    }
  }
  let manual=s("bib_manual")
  if has(manual) or has(s("bibliography")){
    front([参考文献],weight:"bold",size:11pt,sticky:true)
    set text(size:10.5pt)
    render-bib(s("bibliography"),leading:5pt,entry-spacing:5pt)
  }
}
