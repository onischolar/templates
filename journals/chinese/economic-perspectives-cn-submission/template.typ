#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(x)=x not in (none,[],(),"")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let us(a,en:false)=a.affiliation_list.map(u=>if en{u.at("name_en",default:"")}else{u.name}).filter(has).dedup()
  let row(c,font:zh-serif,size:12pt,bold:false,pos:left,indent:0pt,above:0pt,below:6pt)=if has(c){
    block(width:100%,above:above,below:below,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"},top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:(amount:indent,all:true),leading:calc.max(2pt,17.3pt-size),spacing:calc.max(2pt,17.3pt-size),justify:pos==left)
      align(pos,c)
    })
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(width:216mm,height:291mm,margin:(x:80pt,top:96pt,bottom:86pt),
    footer:context{
      set text(font:zh-serif,size:10.5pt)
      align(if calc.odd(here().page()){right}else{left},[— #counter(page).display("1") —])
    },footer-descent:25%)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.3pt,spacing:5.3pt,justify:true)

  set heading(numbering:(..xs)=>{
    let a=xs.pos();let n=a.last()
    if a.len()==1{numbering("一、",n)}
    else if a.len()==2{numbering("（一）",n)}
    else if a.len()==3{numbering("1.",n)}
    else{numbering("（1）",n)}
  })
  show heading:hd=>context {
    let mark=if hd.numbering==none{[]}else{numbering(hd.numbering,..counter(heading).at(hd.location()))}
    block(width:100%,sticky:true,above:9pt,below:9pt,{
      set text(font:if hd.depth<=2{zh-strong}else{zh-serif},size:if hd.depth==1{14pt}else{12pt},
        weight:if hd.depth<=2{"bold"}else{"regular"},top-edge:if hd.depth==1{14pt}else{12pt},bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:5.3pt,justify:false)
      align(if hd.depth==1{center}else{left},[
        #if hd.depth>=2{h(2em)}#mark#if mark!=[]{h(.25em)}#hd.body
      ])
    })
  }
  let star(_)=text("*")
  set footnote.entry(indent:0pt,clearance:11pt,gap:3pt)
  show footnote.entry:e=>context{
    let loc=e.note.location()
    set text(font:zh-serif,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:true)
    [#h(2em)#link(loc,numbering(e.note.numbering,..counter(footnote).at(e.note.location())))#h(.4em)#e.note.body]
  }
  set math.equation(numbering:"(1)",supplement:[式])
  set figure(gap:5pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(1em))
  show figure.caption:set text(font:zh-serif,size:10.5pt,weight:"regular")
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show figure.caption:set align(center)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(align:left+top,inset:(x:3pt,y:2pt))
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  let detail=g("author_details").split("\n").map(l=>l.split("｜"))
  let info=authors.map(a=>{
    let d=detail.find(v=>v.first(default:"")==a.name)
    let fields=(if us(a).len()>0{us(a).join("、")}else{""},
      if d!=none and has(d.at(1,default:"")){"邮政编码："+d.at(1)}else{""},
      if d!=none and has(d.at(2,default:"")){"电子邮箱："+d.at(2)}
      else if has(a.at("email",default:"")){"电子邮箱："+a.email}else{""},
      if d!=none{d.at(3,default:"")}else{""}).filter(has)
    if fields.len()>0{a.name+"，"+fields.join("，")}else{""}
  }).filter(has)
  let fn=if named{
    (if info.len()>0{[#info.join("；")。]}else{[]},
      if has(g("funding")){[基金项目：#g("funding")。]}else{[]},
      if has(s("acknowledgements")){s("acknowledgements")}else{[]}).filter(has)
  }else{()}
  row([#meta.title#if fn.len()>0{footnote(numbering:star,fn.join())}],
    size:22pt,pos:center,above:23pt,below:22pt)
  if authors.len()>0{row(authors.map(a=>a.name).join("　"),size:10.5pt,pos:center,below:18pt)}
  if has(s("abstract")){row([#text(font:zh-strong)[摘要：]#s("abstract")],font:zh-kai,indent:2em)}
  if meta.keywords_list.len()>0{row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("　")],font:zh-kai,indent:2em)}
  if has(s("body")){v(8pt);s("body")}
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
  if has(s("bibliography")){
    block(sticky:true,row([参考文献：],font:zh-strong,bold:true,above:6pt))
    let entries=slots.at("bib_entries",default:())
    let corrections=g("reference_text").split("\n").map(l=>l.split("｜")).filter(x=>x.len()==2 and has(x.last()))
    if entries.len()>0 {
      let revised=entries.map(e=>{
        let c=corrections.find(x=>x.first()==e.key)
        if c!=none{e.insert("body",text(c.last()))}
        e
      })
      render-bib(s("bib_manual"),size:10.5pt,leading:5pt)
      set text(size:10.5pt)
      oni-bib-default(mode:"hanging",entries:revised.filter(e=>e.lang=="zh")+revised.filter(e=>e.lang!="zh"),leading:5pt)
    }else{render-bib(s("bibliography"),size:10.5pt,leading:5pt)}
  }
  if has(g("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0 or has(g("jel")){
    v(12pt)
    if has(g("title_en")){row(g("title_en"),font:latin-serif,size:12pt,bold:true,pos:center,below:6pt)}
    if named{
      let names=authors.map(a=>a.at("name_en",default:"")).filter(has)
      let units=authors.map(a=>us(a,en:true)).flatten().dedup()
      if names.len()>0{row(names.join(", "),font:latin-serif,size:10.5pt,pos:center)}
      if units.len()>0{row("("+units.join("; ")+")",font:latin-serif,size:10.5pt,pos:center)}
    }
    if has(s("abstract-en")){row([#strong[Summary: ]#s("abstract-en")],font:latin-serif,size:10.5pt,indent:2em)}
    if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif,size:10.5pt,indent:2em)}
    if has(g("jel")){row([#strong[JEL Classification: ]#g("jel")],font:latin-serif,size:10.5pt,indent:2em)}
  }
}
