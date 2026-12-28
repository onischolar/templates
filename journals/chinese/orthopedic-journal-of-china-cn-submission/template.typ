#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta:(:),slots:(:))={
  let meta=if meta.is_blind{
    let result=meta
    for (field,anonymous) in (
      ("conflict","anonymous_conflict"),
    ){
      result.insert(field,meta.at(anonymous,default:""))
    }
    result
  }else{meta}
  show:oni-academic-defaults
  show:oni-figures.with(translated:(image:[Fig.],table:[Table]))
  show:oni-caption-en-above
  let p(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let ok(v)=v not in (none,"",[],[ ],())
  let authors=if meta.is_blind{()}else{meta.authors}
  let all=authors.map(a=>a.affiliation_list).flatten()
  let units=all.map(u=>u.name).filter(ok).dedup()
  let en-unit(u)=all.find(a=>a.name==u and ok(a.at("name_en",default:none)))
  let author-list(en:false)=authors.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:none)
    let i=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not en or en-unit(u)!=none)).dedup().map(u=>str(units.position(v=>v==u)+1))
    if ok(n){[#n#if units.len()>1 and i.len()>0{super(i.join(","))}#if a.at("corresponding",default:false){super("*")}]}
  }).filter(ok).join(if en{", "}else{"， "})
  let addresses(en:false)=units.enumerate().filter(((i,u))=>not en or en-unit(u)!=none).map(((i,u))=>[#if units.len()>1{super(str(i+1))}#if en{en-unit(u).name_en}else{u}]).join(if en{"; "}else{"； "})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(leading:5.25pt,spacing:5.25pt,first-line-indent:(amount:2em,all:true),justify:true)
  let line(c,size:10.5pt,font:zh-serif,weight:"regular",a:left,sticky:false,pitch:15.6pt,space:4pt)=if ok(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:weight)
      set par(first-line-indent:0pt,leading:calc.max(3pt,pitch - size),spacing:calc.max(3pt,pitch - size),justify:a==left)
      if a==left{c}else{align(a,c)}
    })
  }
  show footnote.entry:set text(font:zh-serif,size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let notes=()
  if not meta.is_blind{
    if ok(p("funding")){notes.push([基金项目：#p("funding")])}
    if ok(p("author_bio")){notes.push([第一作者：#p("author_bio")])}
    if ok(p("correspondence")){notes.push([\*通信作者：#p("correspondence")])}
  }
  let has-abstract=p("article_type")!="个案报道"
  line([#meta.title#if notes.len()>0{footnote(numbering:_=>[],notes.join(linebreak()))}],font:zh-serif,size:18pt,weight:"bold",a:center,sticky:true,pitch:24pt,space:8pt)
  if notes.len()>0{counter(footnote).update(0)}
  line(author-list(),size:12pt,a:center,sticky:true)
  if units.len()>0{line(addresses(),font:zh-serif,a:center,sticky:true)}
  if has-abstract and ok(s("abstract")){line([#strong[摘　要：]#s("abstract")],space:8pt)}
  if meta.keywords_list.len()>0{line([#strong[关键词：]#meta.keywords_list.join("；")])}
  if ok(p("clc")) or ok(p("document_code")) {
    line([#if ok(p("clc")){[中图分类号：#p("clc")];h(2em)}#if ok(p("document_code")){[文献标识码：#p("document_code")]}])
  }
  line(p("title_en"),font:latin-serif,size:14pt,weight:"bold",a:center,sticky:true,space:7pt)
  line(author-list(en:true),font:latin-serif,size:10.5pt,a:center,sticky:true)
  if units.any(u=>en-unit(u)!=none){line(addresses(en:true),font:latin-serif,a:center,sticky:true)}
  if has-abstract and ok(s("abstract-en")){line([#strong[Abstract: ]#s("abstract-en")],font:latin-serif)}
  if meta.keywords_en_list.len()>0{line([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  set heading(numbering:(..n)=>{let a=n.pos();if a.len()>3{[（#a.last()）]}else{a.map(str).join(".")}},supplement:[节])
  show heading:set text(font:zh-serif,size:10.5pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show heading:set block(sticky:true,above:5.25pt,below:5.25pt)
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(1em))
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:5pt,below:5pt)
  set table(align:left+top,inset:(x:3pt,top:2pt,bottom:6pt))
  show table.cell:set text(font:zh-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:3.75pt,spacing:3.75pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  if ok(s("body")){s("body")}
  if ok(p("conflict")){line([#strong[利益冲突：]#p("conflict")])}
  if not meta.is_blind and ok(p("author_contribution")){line([#strong[作者贡献：]#p("author_contribution")])}
  if not meta.is_blind and ok(s("acknowledgements")){line([#strong[致谢：]#s("acknowledgements")])}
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
  if ok(s("appendix")){ render-appendix(s("appendix")) }
  if ok(s("bibliography")) or ok(s("bib_manual")){
    line([参考文献],font:zh-serif,size:10.5pt,weight:"bold",a:center,sticky:true,pitch:20pt)
    {
      set text(size:10.5pt)
      set par(first-line-indent:0pt,leading:6.6pt,spacing:6.6pt,justify:false)
      let manual=s("bib_manual")
      if manual!=none{manual}
      oni-bib-default(mode:"grid",entries:slots.bib_entries,leading:5.25pt)
    }
  }
}
