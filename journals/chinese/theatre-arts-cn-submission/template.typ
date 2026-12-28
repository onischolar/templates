#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:), slots:(:))={
  // Truncate the running title at a full Latin word; CJK grapheme boundaries remain valid.
  let short-word(v, n, suffix: "") = {
    let c = v.clusters()
    if c.len() <= n { return v }
    let word = regex("[\\p{Latin}\\p{N}\\p{M}]")
    let k = calc.max(0, n)
    let boundary = k
    if k > 0 and c.at(k - 1).match(word) != none and c.at(k).match(word) != none {
      while k > 0 and c.at(k - 1).match(word) != none { k -= 1 }
    }
    while k > 0 and c.at(k - 1).match(regex("^\\s$")) != none { k -= 1 }
    if k == 0 {
      // An overlong initial token is omitted rather than split.
      let rest = c.slice(boundary).join("").replace(regex("^\\S+\\s*"), "")
      if rest != "" and rest != v { short-word(rest, n, suffix: suffix) } else { "" }
    } else { c.slice(0, k).join("") + suffix }
  }

  let other-style = meta.at("style", default: none) not in (none, "", "https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E6%94%BF%E6%B2%BB%E7%BB%8F%E6%B5%8E%E5%AD%A6%E8%AF%84%E8%AE%BA/%E6%94%BF%E6%B2%BB%E7%BB%8F%E6%B5%8E%E5%AD%A6%E8%AF%84%E8%AE%BA.csl")
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let get(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:[])
  let p(v)=v not in (none,"",[],[ ],())
  let circle(n)=if n>=1 and n<=20{str.from-unicode(9311+n)}else if n<=35 and n>=21{str.from-unicode(12860+n)}else if n<=50 and n>=36{str.from-unicode(12941+n)}else{numbering("(1)",n)}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(width:555.57pt,height:753.99pt,margin:(x:85pt,top:120pt,bottom:74pt),header-ascent:39%,
    header:context{
      let page-no=counter(page).get().first()
      let odd=calc.odd(page-no)
      let short=if p(get("running_title")){get("running_title")}else{meta.title}
      let pub=if p(get("year")) and p(get("issue")){[#get("year") 年第 #get("issue") 期#if p(get("total_issue")){[（总第 #get("total_issue") 期）]}]}else{[]}
      let htitle=text(font:zh-sans,size:8.5pt,if short.clusters().len()>26{short-word(short,25,suffix:"…")}else{short})
      set par(first-line-indent:0pt,leading:2pt,spacing:0pt)
      let folio=text(font:latin-serif,size:11.3pt,str(page-no))
      let rule=line(angle:90deg,length:21pt,stroke:.6pt)
      let leftlabel=stack(dir:ttb,spacing:1pt,text(font:zh-serif,weight:"bold",size:9pt,[戏 剧 艺 术]),text(font:zh-sans,size:6.5pt,[上海戏剧学院学报]))
      if odd{
        align(right,stack(dir:ltr,spacing:5pt,align(right,stack(dir:ttb,spacing:1pt,htitle,if p(pub){text(size:7pt,pub)}else{[]})),rule,folio))
      }else{align(left,stack(dir:ltr,spacing:5pt,folio,rule,leftlabel))}
    })
  set text(font:zh-serif,size:10.5pt,top-edge:1em,bottom-edge:0pt,lang:"zh")
  set par(first-line-indent:2em,justify:true,leading:6.5pt,spacing:6.5pt)
  set heading(numbering:(..ns)=>{
    let a=ns.pos()
    if a.len()==1 {numbering("一、",a.last())}
    else if a.len()==2 {numbering("（一）",a.last())}
    else if a.len()==3{numbering("1.",a.last())}
    else{numbering("（1）",a.last())}
  })
  show heading:set text(font:zh-sans,size:11pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(sticky:true,above:6.5pt,below:6.5pt)
  show heading.where(level:1):set align(center)
  // Native footnotes are the source-accurate citation input; the CSL fallback is not a replacement for manually formatted source-specific citations.
  // True page-based numbering applies both to manual notes and generated notes.
  let targets=slots.bib_entries.filter(e=>e.target!=none).map(e=>label(e.target))
  show link:it=>if not other-style and (it.dest in targets) {it.body}else{it}
  set footnote.entry(separator:line(length:100%,stroke:.5pt),gap:3pt,clearance:11pt)
  show footnote.entry:set text(font:zh-serif,size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt)
  show footnote.entry:it=>{show super:s=>s.body;it}
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.55em))
  show figure.caption:set text(size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,align(center,c))
  show figure.where(kind:table):f=>{
    if f.caption!=none{block(width:100%,sticky:true,below:f.gap,align(center,f.caption))}
    set align(center)
    show block:set block(breakable:true)
    f.body
  }
  set table(align:left+top,stroke:none,inset:(x:3pt,y:3pt))
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show table:t=>{
    let head=t.children.at(0,default:none)
    if head!=none and head.func()==table.header and not t.children.any(x=>x.func()==table.hline){
      table(columns:t.columns,align:t.align,table.header(table.hline(stroke:.75pt),..head.children,table.hline(stroke:.5pt)),..t.children.slice(1),table.hline(stroke:.75pt))
    }else{t}
  }
  set math.equation(numbering:"(1)",number-align:end)
  let plain(c)={set par(first-line-indent:0pt,justify:false);c}
  let front(c)={
    set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
    set par(first-line-indent:0pt,justify:true,leading:5.8pt,spacing:5.8pt)
    c
  }
  v(33.6pt)
  block(width:100%,sticky:true,above:0pt,below:27pt,
    align(center,plain(text(font:zh-serif,weight:"bold",size:18.6pt,meta.title))))
  if named and (authors.len()>0 or p(get("translator"))){
    block(width:100%,sticky:true,above:0pt,below:25pt,align(center,plain(text(size:10.3pt,[
      #authors.map(a=>a.name).join("　")#if p(get("translator")){[　#get("translator") 译]}
    ]))))
  }
  pad(x:16pt,front({
    if p(slot("abstract")){[#strong[内容摘要：]#slot("abstract")];parbreak()}
    if meta.keywords_list.len()>0{[#strong[关 键 词：]#meta.keywords_list.join("　")];parbreak()}
    let codes=()
    if p(get("clc")){codes.push([中图分类号：#get("clc")])}
    if p(get("document_code")){codes.push([文献标识码：#get("document_code")])}
    if p(get("article_number")){codes.push([文章编号：#get("article_number")])}
    if codes.len()>0{codes.join([　]);parbreak()}
    if p(get("title_en")) or p(slot("abstract-en")) or meta.keywords_en_list.len()>0{
      v(25pt)
      set text(font:latin-serif,lang:"en",size:8.7pt,top-edge:8.7pt,bottom-edge:0pt)
      set par(leading:6pt,spacing:6pt)
      if p(get("title_en")){[#strong[Title:] #get("title_en")];parbreak()}
      let names=authors.map(a=>a.at("name_en",default:"")).filter(p)
      if names.len()>0{[#strong[Author:] #names.join(", ")];parbreak()}
      if named and p(get("translator_en")){[#strong[Translator:] #get("translator_en")];parbreak()}
      if p(slot("abstract-en")){[#strong[Abstract:] #slot("abstract-en")];parbreak()}
      if meta.keywords_en_list.len()>0{[#strong[Keywords:] #meta.keywords_en_list.join("; ")];parbreak()}
    }
  }))
  v(12pt)
  slot("body")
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
  if p(slot("appendix")){ render-appendix(slot("appendix")) }
  let manual-bib = slots.at("bib_manual", default:none)
  if other-style and (slots.bib_entries.len() > 0 or manual-bib not in (none, [], [ ], "")) {
    parbreak()
    slots.bibliography
  } else if not other-style and manual-bib not in (none, [], [ ], "") {
    block(width:100%,above:5pt,below:5pt,text(style:"italic",
      if meta.at("lang",default:"zh-CN") in ("zh-TW","zh-HK","zh-Hant") { [本刊採用隨文註釋，不列文末參考文獻表。手錄書目仍保留在原稿，請將相關條目移入相應註釋。] }
      else if meta.at("lang_code",default:"zh")=="zh" { [本刊采用随文注释，不列文末参考文献表。手录书目仍保留在原稿，请将相关条目移入相应注释。] }
      else { [This journal uses notes rather than an end-of-text reference list. Your manually entered references remain in the manuscript; move the relevant entries into the corresponding notes before submission.] }
    ))
  }
  if named{
    if p(slot("acknowledgements")){heading(numbering:none)[致谢];slot("acknowledgements")}
    if authors.len()>0{
      for a in authors{
        let units=a.affiliation_list.map(u=>u.name).filter(p).dedup()
        let bio=a.at("biography",default:"")
        if units.len()>0 or p(bio){plain(text(size:9pt,[#strong[作者简介：]#a.name#if units.len()>0{[：#units.join("；")]}#if p(bio){[，#bio]}]));parbreak()}
      }
    }
    if p(get("funding")){plain(text(size:9pt,[#strong[基金项目：]#get("funding")]))}
  }
}
