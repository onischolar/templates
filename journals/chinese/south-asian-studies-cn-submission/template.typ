#import "/__oni__/prelude.typ": *

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  show: oni-figures
  let get(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let signed=not meta.is_blind
  let authors=if signed{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:28mm,numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  set footnote.entry(separator:line(length:30%,stroke:.5pt),gap:3pt,clearance:8pt)
  show footnote.entry:set text(font:zh-serif,size:10pt,top-edge:10pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:true)
  show footnote.entry:it=>{show super:x=>x.body;it}
  let centered(c,size:12pt,font:zh-serif,weight:"regular",above:3pt,below:5pt)=if has(c){
    block(width:100%,above:above,below:below,sticky:true,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
      align(center,c)
    })
  }
  let front(c,font:zh-serif,size:11pt)=if has(c){
    block(width:100%,above:3pt,below:4pt,{
      set text(font:font,size:size,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:true)
      align(left,c)
    })
  }
  let info=()
  if signed{
    if has(get("funding")){info.push([基金项目：#get("funding")])}
    if has(get("author_profile")){info.push([作者简介：#get("author_profile")])}
    for a in authors{
      let us=a.affiliation_list.map(u=>u.name).filter(has).dedup()
      if us.len()>0 or has(a.at("email",default:none)){
        info.push([#a.name#if us.len()>0{[：#us.join("；")]}#if has(a.at("email",default:none)){[　#a.email]}])
      }
    }
    if has(get("corresponding")){info.push([通信作者：#get("corresponding")])}
    if has(get("contact_address")){info.push([通信地址：#get("contact_address") #get("postal_code")])}
    if has(get("phone")){info.push([联系电话：#get("phone")])}
  }
  let info-body=if info.len()>0{
    set text(font:zh-serif,size:10pt,top-edge:10pt,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    line(length:30%,stroke:.45pt)
    for x in info{block(width:100%,x)}
  }
  if info.len()>0{
    context{
      if measure(info-body,width:154mm).height < 145pt{
        place(bottom,float:true,clearance:9pt,info-body)
      }else{info-body}
    }
  }
  centered(meta.title,size:20pt,font:zh-serif,weight:"bold",above:0pt,below:8pt)
  if has(get("subtitle")){centered([——#get("subtitle")],size:14pt)}
  if authors.len()>0{centered(authors.map(a=>a.name).join(h(1em)),size:13pt,above:7pt,below:13pt)}
  if has(slot("abstract")){front([#strong[【内容提要】]#slot("abstract")])}
  if meta.keywords_list.len()>0{front([#strong[【关键词】]#meta.keywords_list.join("　")])}
  set heading(numbering:(..args)=>{
    let n=args.pos()
    if n.len()==1{numbering("一、",n.last())}
    else if n.len()==2{numbering("（一）",n.last())}
    else if n.len()==3{numbering("1.",n.last())}
    else{numbering("（1）",n.last())}
  })
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:6pt,justify:false)
  show heading:set block(above:8pt,below:6pt,sticky:true)
  show heading.where(level:1):set align(center)
  show figure.caption:set text(font:zh-serif,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(center,c))
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top)
  show table.cell:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  slot("body")
  if signed and has(slot("acknowledgements")){front([致谢：#slot("acknowledgements")])}
  if has(slot("appendix")){
    let app-label = [附录]
    let app = slot("appendix")
    let app-number(..args) = {
      let ns = args.pos()
      if ns.len() == 1 { [#app-label #numbering("A", ns.first())] } else { numbering("A.1", ..ns) }
    }
    let app-item-number(n) = [#numbering("A", calc.max(1, counter(heading).get().at(0, default: 1)))#n]
    set heading(numbering: app-number, supplement: app-label)
    counter(heading).update(0)
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(math.equation).update(0)
    show heading.where(level: 1): h => {
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
      h
    }
    show figure.where(kind: image): set figure(numbering: app-item-number)
    show figure.where(kind: table): set figure(numbering: app-item-number)
    show math.equation.where(block: true): set math.equation(numbering: n => [(#app-item-number(n))])
    let children = app.at("children", default: (app,))
    if not children.any(h => h.func() == heading and h.depth == 1) {
      heading(numbering: none, [#app-label A])
      counter(heading).update(1)
    }
    app
  }
  let manual=slots.at("bib_manual",default:none)
  let bibliography=slots.at("bibliography",default:none)
  let other-style=meta.at("style",default:none) not in (none,"","https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E5%9B%BD%E9%99%85%E6%94%BF%E6%B2%BB%E7%A0%94%E7%A9%B6/%E5%9B%BD%E9%99%85%E6%94%BF%E6%B2%BB%E7%A0%94%E7%A9%B6.csl")
  let show-bib=bibliography not in (none,[],[ ]) and (manual not in (none,[],[ ]) or other-style)
  if show-bib and (other-style or slots.bib_entries.len()>0){parbreak();bibliography}
  else if manual not in (none,[],[ ]) {footnote(manual)}
  if has(get("title_en")) or has(slot("abstract-en")) or meta.keywords_en_list.len()>0{
    centered(get("title_en"),font:latin-serif,size:13pt,weight:"bold",above:8pt)
    let en=authors.map(a=>a.at("name_en",default:"")).filter(has)
    if en.len()>0{centered([By #en.join(" & ")],font:latin-serif,size:11pt)}
    if has(slot("abstract-en")){front([#strong[ABSTRACT: ]#slot("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0{front([#strong[KEY WORDS: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  }
}
