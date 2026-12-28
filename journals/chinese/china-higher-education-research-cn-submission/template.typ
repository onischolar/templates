#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let vstr(k)=meta.at(k,default:"")
  let val(k)=slots.at(k,default:[])
  let authors=if meta.is_blind{()}else{meta.authors}
  let song=zh-serif+latin-serif
  let head=zh-sans+latin-serif
  let mid(body,size,font:head,weight:"bold")=align(center,block(width:100%,sticky:true,{
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    text(body,font:font,size:size,weight:weight)
  }))
  let field(label,value,density:6pt,small:10.5pt)=block(width:100%,{
    set text(size:small)
    set par(first-line-indent:0pt,leading:density,spacing:density,justify:true)
    [#strong(label)#value]
  })
  let joined-notes={
    let private=vstr("bios").split("\n")
    authors.enumerate().map(((i,a))=>{
      let line=private.at(i,default:"")
      let aff=a.at("affiliation",default:"")
      if line!=""{[#a.name，#line]}
      else if aff!=""{[#a.name，#aff]}
      else{none}
    }).filter(x=>x!=none).join([；])
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:25mm,y:27mm),header:none,footer:none,numbering:none)
  set text(font:song,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:21pt,all:true),leading:6pt,spacing:6pt,justify:true)
  mid(meta.title,18pt)
  if authors.len()>0{v(6pt);mid(authors.map(a=>box(a.name)).join([　]),12pt,font:song,weight:"regular")}
  if val("abstract")!=[]{v(7pt);field([摘　要：],val("abstract"))}
  if meta.keywords_list.len()>0{field([关键词：],meta.keywords_list.join("；"))}
  if vstr("title_en")!=""{v(8pt);mid(vstr("title_en"),14pt,font:latin-serif)}
  let en=authors.map(a=>a.at("name_en",default:"")).filter(n=>n!="")
  if en.len()>0{v(4pt);mid(en.map(n=>box(n)).join([　]),11pt,font:latin-serif,weight:"regular")}
  if val("abstract-en")!=[]{v(5pt);field([Abstract: ],val("abstract-en"))}
  if meta.at("keywords_en_list",default:()).len()>0{field([Keywords: ],meta.keywords_en_list.join("; "))}
  if not meta.is_blind{
    if joined-notes!=none and joined-notes!=[]{v(6pt);field([作者简介：],joined-notes,small:9.5pt)}
    let a=authors.find(a=>a.name==vstr("contact_author"))
    if a!=none and vstr("contact_details")!=""{field([联系人：],[#a.name，#vstr("contact_details")],small:9.5pt)}
    if vstr("funding")!=""{field([基金项目：],vstr("funding"),small:9.5pt)}
  }
  let numbers=("一、","（一）","1.","（1）")
  set heading(numbering:(..args)=>{
    let n=args.pos()
    numbering(numbers.at(calc.min(n.len(),4)-1),n.last())
  })
  show heading:set block(above:7pt,below:6pt,sticky:true)
  show heading:set text(font:head,weight:"bold")
  show heading.where(level:1):set text(size:13pt)
  show heading.where(level:2):set text(size:11pt)
  show heading.where(level:4):set text(font:song,weight:"regular")
  set figure(gap:5pt)
  set figure.caption(separator:h(.6em))
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(stroke:none,inset:(x:2.5pt,y:2.8pt),align:center)
  show table:set text(size:9.5pt)
  show table:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show table:t=>{
    let h=t.children.at(0,default:none)
    if h!=none and h.func()==table.header and not t.children.any(c=>c.func()==table.hline){
      table(columns:t.columns,table.header(table.hline(stroke:1pt),..h.children,table.hline(stroke:.5pt)),
        ..t.children.slice(1),table.hline(stroke:1pt))
    }else{t}
  }
  set math.equation(numbering:"（1）",number-align:right)
  slots.body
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
  if val("appendix")!=[]{ render-appendix(val("appendix")) }
  if not meta.is_blind and val("acknowledgements")!=[]{heading(numbering:none)[致谢];val("acknowledgements")}
  if slots.bibliography!=none and slots.bibliography!=[]{
    heading(numbering:none)[参考文献]
    render-bib(slots.bibliography,size:9.5pt,leading:5pt,entry-spacing:5pt)
  }
}
