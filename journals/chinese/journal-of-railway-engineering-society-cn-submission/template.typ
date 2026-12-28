#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show: oni-caption-en-above
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let ok(x)=x not in (none,[],[ ],"",())
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let all-units=authors.map(a=>a.affiliation_list).flatten()
  let units=all-units.map(u=>u.name).filter(ok).dedup()
  let translated(u)=all-units.find(x=>x.name==u and ok(x.at("name_en",default:none)))
  let no(u)=str(units.position(x=>x==u)+1)
  let names(en:false)=authors.map(a=>{
    let name=a.at(if en{"name_en"}else{"name"},default:"")
    let ids=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not en or translated(u)!=none)).dedup().map(no)
    if ok(name){[#name#if units.len()>1 and ids.len()>0{super(ids.join(","))}]}
  }).filter(ok).join(if en{", "}else{"  "})
  let addresses(en:false)={
    let list=units.filter(u=>not en or translated(u)!=none).map(u=>[
      #if units.len()>1{[#no(u). ]}#if en{translated(u).name_en}else{u}
    ])
    if list.len()>0{[(#list.join(if en{[；]}else{[；]}))]}
  }
  let ink=black
  let row(c,size:9pt,font:zh-serif,weight:"regular",pos:left,above:0pt,below:0pt,sticky:false)=if ok(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:if size>=14pt{4pt}else{calc.max(2pt,13pt-size)},spacing:5pt,justify:pos==left)
      align(pos,c)
    })
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:20mm,top:20mm,bottom:20mm),columns:2,
    header:context {
      set text(font:zh-kai,size:9pt)
      align(left,[铁道工程学报])
      line(length:100%,stroke:.5pt)
    },
    numbering:"1",number-align:center)
  set columns(gutter:21.25pt)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:3.5pt,spacing:3.5pt,justify:true)
  let front={
    if not blind and ok(g("article_no")){row([文章编号：#g("article_no")],size:9pt)}
    row([#meta.title#if not blind and ok(g("funding")){super([\*])}],size:20pt,
      font:zh-strong,pos:center,above:14pt,below:12pt,sticky:true)
    row(names(),size:14pt,font:zh-fangsong,pos:center,below:4pt,sticky:true)
    row(addresses(),size:9pt,pos:center,below:8pt)
    if ok(s("abstract")){
      row([#text(font:zh-strong)[摘要：]#if ok(g("conclusion_zh")){strong[研究目的：]}#s("abstract")],size:9pt)
    }
    if ok(g("conclusion_zh")){
      row([#strong(if g("result_type")=="result"{"研究结果："}else{"研究结论："})#g("conclusion_zh")],size:9pt)
    }
    if meta.keywords_list.len()>0{
      row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],size:9pt,above:3pt)
    }
    if ok(g("clc")){row([#text(font:zh-strong)[中图分类号：]#g("clc")#h(2em)#text(font:zh-strong)[文献标识码：A]],size:9pt)}
    row(g("title_en"),size:14pt,font:latin-serif,weight:"bold",pos:center,above:6pt,below:6pt,sticky:true)
    row(names(en:true),size:9pt,font:latin-serif,pos:center,sticky:true)
    row(addresses(en:true),font:latin-serif,pos:center,below:6pt)
    if ok(s("abstract-en")){
      row([#strong[Abstract: ]#if ok(g("conclusion_en")){strong[Research purposes: ]}#s("abstract-en")],size:9pt,font:latin-serif)
    }
    if ok(g("conclusion_en")){
      row([#strong(if g("result_type")=="result"{"Research results: "}else{"Research conclusions: "})#g("conclusion_en")],size:9pt,font:latin-serif)
    }
    if meta.keywords_en_list.len()>0{
      row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],size:9pt,font:latin-serif,above:3pt)
    }
  }
  let notes={
    if not blind and ok(g("funding")){row([\* 基金项目：#g("funding")],size:9pt)}
  }
  if g("front_mode")=="separate"{
    page(columns:1,{
      front
      if ok(notes){v(12pt);line(length:38%,stroke:.5pt);notes}
    })
  }else{
    place(top,scope:"parent",float:true,clearance:12pt,block(width:100%,front))
    if ok(notes){place(bottom,scope:"parent",float:true,clearance:8pt,block(width:100%,{
      line(length:38%,stroke:.5pt);notes
    }))}
  }
  set heading(numbering:"1.1")
  show heading:set text(font:zh-serif,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(font:zh-strong,size:12pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show heading:set block(above:3.5pt,below:3.5pt,sticky:true)
  show heading.where(level:1):it=>if it.body in ([引言],[前言],[Introduction]){
    counter(heading).update(0)
    heading(level:1,numbering:none)[#h(0pt)#it.body]
  }else{it}
  set figure(numbering:"1",gap:5pt)
  show figure:set block(above:3pt,below:3pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:9pt,weight:"regular")
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show figure.caption:set align(center)
  set table(align:left+top,inset:(x:3pt,y:2pt))
  show table:set text(size:7.5pt)
  show table:set par(first-line-indent:0pt,leading:6.5pt,spacing:6.5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  show footnote.entry:set text(size:8pt,font:zh-serif)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  if ok(s("body")){s("body")}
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
  if not blind and ok(s("acknowledgements")){row([致谢：],font:zh-strong,sticky:true);s("acknowledgements")}
  if not blind{
    if ok(g("bio")){row([作者简介：#g("bio")],size:9pt,above:7pt)}
    let emails=authors.map(a=>a.at("email",default:"")).filter(ok).dedup().join("；")
    if ok(g("corresponding")){row([通信作者：#g("corresponding")],size:9pt)}
    else if ok(emails){row([作者邮箱：#emails],size:9pt)}
  }
  if ok(s("bibliography")) or slots.at("bib_entries",default:()).len()>0{
    set page(columns:1)
    row([参考文献：],size:10.5pt,font:zh-strong,pos:left,above:8pt,below:8pt,sticky:true)
    {
      set par(justify:false)
      render-bib(s("bibliography"),size:9pt,leading:5pt,hanging-indent:17.86pt)
    }
  }
}
