#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let meta = {
    let out = meta
    if meta.is_blind {
      for (key, safe) in (("conflict","anonymous_conflict"),) { out.insert(key, meta.at(safe, default: "")) }
    }
    out
  }
  show:oni-academic-defaults
  show:oni-figures.with(translated:(image:[Fig.],table:[Table]),layout:p=>{
    let caps=block(width:100%,sticky:p.above,above:if p.above{0pt}else{4pt},below:if p.above{4pt}else{0pt},{
      set text(font:zh-serif,size:12pt,weight:"regular")
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
      align(center,p.captions)
    })
    let note=if p.note!=none{block(width:100%,above:3pt,below:3pt,{
      set text(font:zh-serif,size:10.5pt)
      set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
      align(left,p.note)
    })}
    if p.above{caps;p.body;note}
    else{p.body;note;caps}
    p.footnotes
  })
  let has(v)=v not in (none,[],[ ],"",())
  let s(k)=slots.at(k,default:none)
  let f(k)=meta.at(k,default:"")
  let people=if meta.is_blind{()}else{meta.authors}
  let all=people.map(a=>a.affiliation_list).flatten()
  let names=all.map(a=>a.name).filter(has).dedup()
  let idx(u)=str(names.position(x=>x==u)+1)
  let enunit(u)=all.find(x=>x.name==u and has(x.at("name_en",default:"")))
  let authorline(en:false)=people.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:"")
    let ns=a.affiliation_list.map(x=>x.name).filter(x=>x in names and (not en or enunit(x)!=none)).dedup().map(idx)
    if has(n){[#n#if names.len()>1 and ns.len()>0 or a.at("corresponding",default:false){super([#ns.join(",")#if a.at("corresponding",default:false){text("*")}])}]}
  }).filter(has).join(if en{", "}else{"，"})
  let unitline(en:false)=names.filter(x=>not en or enunit(x)!=none).map(x=>[#if names.len()>1{[#idx(x). ]}#if en{enunit(x).name_en}else{x}])
  let mail=people.filter(a=>a.at("corresponding",default:false)).map(a=>a.at("email",default:"")).filter(has).dedup()
  set document(title:meta.title,author:people.map(a=>a.name))
  let kind=meta.at("article_type",default:"基础研究")
  let review=kind=="综述"
  set page(paper:"a4",margin:(x:31.75mm,y:25.4mm),numbering:"1",number-align:center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let row(c,size:12pt,font:zh-serif,bold:false,a:left,sticky:false,space:3pt)=if has(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:if size==12pt{6pt}else{3pt},spacing:6pt,justify:false)
      align(a,c)
    })
  }
  if has(s("body")) or has(s("abstract")){row(kind,a:right,bold:true,font:zh-kai)}
  row(meta.title,bold:true,sticky:true,space:6pt)
  if review{row(f("title_en"),font:latin-serif,bold:true,sticky:true)}
  let u=unitline()
  if has(authorline()){
    row([#authorline()#if u.len()>0{[（#u.join("；")）]}],sticky:true)
  }
  if not meta.is_blind{
    if has(f("funding")) or has(f("funding_en")){
      row([#strong[[基金项目]] #f("funding") #f("funding_en")],size:10.5pt,space:1pt)
    }
    if has(f("author_bio")){row([#strong[[作者简介]] #f("author_bio")],size:10.5pt,space:1pt)}
    if has(f("correspondence")) or mail.len()>0{
      row([#strong[[通信作者]] #f("correspondence") #if mail.len()>0{[E-mail: #mail.join("; ")]}],size:10.5pt,space:1pt)
    }
    if has(f("contact")){row(f("contact"),size:10.5pt,space:1pt)}
  }
  if has(s("abstract")){row([#strong[[摘 要]] #s("abstract")])}
  if meta.keywords_list.len()>0{row([#strong[[关键词]] #meta.keywords_list.join("；")])}
  if (f("clc"),f("document_code"),f("doi")).any(has){
    row([#if has(f("clc")){[#strong[[中图分类号]] #f("clc") #h(1em)]}#if has(f("document_code")){[#strong[[文献标识码]] #f("document_code") #h(1em)]}#if has(f("doi")){[#strong[[DOI]] #f("doi")]}])
  }
  if has(f("trial_registration")){row([#strong[[临床试验注册号]] #f("trial_registration")])}
  if not review{row(f("title_en"),font:latin-serif,bold:true,sticky:true,space:6pt)}
  let eu=unitline(en:true)
  if not review or has(s("abstract-en")) or meta.keywords_en_list.len()>0{
    if has(authorline(en:true)){
      row([#authorline(en:true)#if eu.len()>0{[ (#eu.join("; "))]}],font:latin-serif,sticky:true)
    }
    if has(s("abstract-en")){row([#strong[[Abstract]] #s("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0{row([#strong[[Key words]] #meta.keywords_en_list.join("; ")],font:latin-serif)}
  }
  if has(f("trial_registration_en")){row([#strong[[Trial Registration]] #f("trial_registration_en")],font:latin-serif)}
  let hnum(..ns)={
    let n=ns.pos()
    numbering("1.1",..n)
  }
  set heading(numbering:hnum)
  show heading:set text(font:zh-serif,size:12pt,weight:"bold")
  show heading.where(level:1):set text(font:zh-serif,size:12pt,weight:"bold")
  show heading.where(level:2):set text(font:zh-serif,size:12pt,weight:"bold")
  let separate=if review{heading.where(level:1).or(heading.where(level:2))}else{heading}
  show separate:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:it=>{
    let intro=it.level==1 and it.body in ([引言],[前言],[Introduction])
    if intro{counter(heading).update(0)}
    else if review and it.level>=3{
      [#if it.numbering!=none{context counter(heading).display(it.numbering);h(.5em)}#text(font:zh-fangsong,weight:"regular",it.body)#h(.5em)]
    }else{
      block(width:100%,above:6pt,below:6pt,sticky:true,[#if it.numbering!=none{counter(heading).display(it.numbering);h(1em)}#it.body])
    }
  }

  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:6pt,below:6pt)
  set figure.caption(separator:h(.5em))
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set text(font:zh-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  if has(s("body")){if review{oni-run-in-headings(s("body"),levels:(3,4,5))}else{s("body")}}
  let render-appendix(doc, lab: "附录", formula-label: [式], flow: x => x, heading-style: none) = {
    counter(heading).update(0)
    set heading(supplement: lab, numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { lab + " " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    })
    show heading.where(level: 1): h => if heading-style == none { h } else { context {
      let n = if h.numbering == none { [] } else { numbering(h.numbering, ..counter(heading).at(h.location())) }
      heading-style(if n == [] { h.body } else { [#n #h.body] })
    }}
    let nodes = doc.fields().at("children", default: (doc,))
    let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
    let part(content, letter) = {
      for kind in (image, table) { counter(figure.where(kind: kind)).update(0) }
      counter(math.equation).update(0)
      let num(n) = letter + str(n)
      show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: num)
      show math.equation.where(block: true): set math.equation(numbering: n => "(" + num(n) + ")", supplement: formula-label)
      flow(content)
    }
    if cuts.len() == 0 {
      heading(numbering: none)[#lab A]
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
  if has(s("appendix")){
    render-appendix(s("appendix"),flow:x=>if review{oni-run-in-headings(x,levels:(3,4,5))}else{x})
  }
  if not meta.is_blind and has(s("acknowledgements")){row([#strong[致谢：]#s("acknowledgements")],size:10.5pt)}
  if has(f("conflict")){row([#strong[利益冲突] #f("conflict")])}
  if not meta.is_blind and has(f("author_contribution")){row([#strong[作者贡献] #f("author_contribution")])}
  if has(f("genai")){row([#strong[生成式人工智能使用说明] #f("genai")])}
  if has(s("bib_manual")) or has(s("bibliography")){
    row([[参 考 文 献]],font:zh-serif,bold:true,size:12pt,sticky:true)
    render-bib(s("bibliography"),size:12pt,leading:6pt,hanging-indent:2em)
  }
  if not meta.is_blind and has(f("received")){row([#strong[[收稿日期]] #f("received")],size:10.5pt,a:right,space:1pt)}
  if not meta.is_blind and has(f("revised")){row([#strong[[修回日期]] #f("revised")],size:10.5pt,a:right,space:1pt)}
}
