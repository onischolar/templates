#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(continued:(i,last)=>if i==0{none}else{block({[（续）];v(4pt)})},repeat-caption:true)
  show:oni-figures.with(translated:(image:[Fig.],table:[Table]))
  show:oni-caption-en-above
  let s(k)=slots.at(k,default:none)
  let p(k)=meta.at(k,default:"")
  let has(x)=x not in (none,[],[ ],"",())
  let authors=if meta.is_blind{()}else{meta.authors}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:28mm,top:25mm,bottom:25mm),numbering:"1",number-align:center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.5pt,spacing:5.5pt,justify:true)
  let row(c,size:10.5pt,font:zh-serif,bold:false,a:left,above:6pt,below:6pt,sticky:false)=if has(c){
    block(width:100%,sticky:sticky,above:above,below:below,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt,justify:a==left)
      align(a,c)
    })
  }
  set footnote(numbering:"〔1〕")
  show footnote.entry:set text(font:zh-serif,size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  // Author information resides on the first page; the following article is anonymous.
  if not meta.is_blind and (authors.len()>0 or (p("author_bio"),p("contact"),p("funding"),s("acknowledgements")).any(has)){
    row(meta.title,size:16pt,a:center,bold:true,above:18pt,below:12pt,sticky:true)
    row([作者信息],font:zh-strong,size:15pt,bold:true,a:center)
    if authors.len()>0{
      for author in authors{
        row(author.name,font:zh-strong,bold:true)
        let units=author.affiliation_list.map(u=>u.name).filter(has).dedup()
        if units.len()>0{row([工作单位：#units.join("；")])}
        let email=author.at("email",default:"")
        if has(email){row([电子邮箱：#email])}
      }
    }
    if has(p("author_bio")){row([作者简介：#p("author_bio")])}
    if has(p("contact")){row([联系方式：#p("contact")])}
    if has(p("funding")){row([基金项目：#p("funding")])}
    if has(s("acknowledgements")){row([致谢：#s("acknowledgements")])}
    pagebreak(weak:true)
  }

  if has(p("section")){row([·#p("section")·],font:zh-strong,size:10.5pt,above:5pt)}
  row(meta.title,size:20pt,font:zh-serif,bold:false,a:center,above:16pt,below:20pt,sticky:true)
  if has(s("abstract")){
    row([#text(font:zh-strong,weight:"bold")[内容提要：]#s("abstract")],size:9pt,font:zh-serif)
  }
  if meta.keywords_list.len()>0{
    row([#text(font:zh-strong,weight:"bold")[关键词：]#meta.keywords_list.join("；")],size:9pt,font:zh-serif,below:10pt)
  }
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()==1{numbering("一、",n.first())}
    else if n.len()==2{numbering("（一）",n.last())}
    else if n.len()==3{numbering("1.",n.last())}
    else{n.map(str).join(".")}
  })
  show heading:set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt,justify:false)
  show heading:set block(above:12pt,below:7pt,sticky:true)
  show heading.where(level:1):set text(font:zh-kai,size:14pt,weight:"regular")
  show heading.where(level:2):set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:3):set text(font:zh-serif,size:10.5pt,weight:"bold")
  show heading.where(level:1):set align(center)
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:8pt,below:8pt)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,{
    set text(size:9pt,font:zh-serif)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    align(center,c)
    if c.position==top{v(4pt)}
  })
  set figure.caption(separator:h(.5em))
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  if has(s("body")){s("body")}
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
  let manual=slots.at("bib_manual",default:none)
  let bibliography=slots.at("bibliography",default:none)
  let other-style=meta.at("style",default:none) not in (none,"","https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E6%B3%95%E5%AD%A6%E5%BC%95%E6%B3%A8%E6%89%8B%E5%86%8C%EF%BC%88%E7%AC%AC%E4%BA%8C%E7%89%88%EF%BC%8C%E5%A4%9A%E8%AF%AD%E8%A8%80%EF%BC%8C%E9%87%8D%E5%A4%8D%E5%BC%95%E7%94%A8%E4%B8%8D%E7%9C%81%E7%95%A5%EF%BC%89/%E6%B3%95%E5%AD%A6%E5%BC%95%E6%B3%A8%E6%89%8B%E5%86%8C%EF%BC%88%E7%AC%AC%E4%BA%8C%E7%89%88%EF%BC%8C%E5%A4%9A%E8%AF%AD%E8%A8%80%EF%BC%8C%E9%87%8D%E5%A4%8D%E5%BC%95%E7%94%A8%E4%B8%8D%E7%9C%81%E7%95%A5%EF%BC%89.csl")
  let show-bib=bibliography not in (none,[],[ ]) and (manual not in (none,[],[ ]) or other-style)
  if show-bib {parbreak();bibliography}
  if has(p("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0{
    let english=block(width:100%,{
      row(p("title_en"),size:12pt,font:latin-serif,bold:true,a:center,above:14pt,sticky:true)
      if has(s("abstract-en")){row([#strong[[Abstract] ]#s("abstract-en")],font:latin-serif)}
      if meta.keywords_en_list.len()>0{row([#strong[[Key words] ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
    })
    context {if measure(english,width:154mm).height < 100mm{block(breakable:false,english)}else{english}}
  }
}
