#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let m(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let has(v) = v not in ("", none, [])
  let named = not meta.is_blind
  let people = if named { meta.authors } else { () }
  let units = people.map(a=>a.affiliation_list).flatten()
  let orgs = units.map(u=>u.name).filter(has).dedup()
  let english(n) = units.find(u=>u.name==n and has(u.at("name_en",default:"")))
  let byline(en: false) = people.filter(a=>not en or has(a.at("name_en",default:""))).map(a=>{
    let ids = a.affiliation_list.map(u=>orgs.position(n=>n==u.name)).filter(i=>i!=none).map(i=>str(i+1)).dedup()
    [#if en {a.name_en}else{a.name}#if orgs.len()>1 and ids.len()>0 {super(ids.join(","))}#if a.at("corresponding",default:false) {super("*")}]
  }).join(if en{[, ]}else{[，]})
  let affiliations(en:false) = orgs.enumerate().filter(((i,n))=>not en or english(n)!=none).map(((i,n))=>[
    #if orgs.len()>1 { [#(i+1). ] }
    #if en {english(n).name_en}else{n}
  ]).join(if en{[; ]}else{[；]})
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(x:25mm,y:25mm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt,fill:black)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let front(c,size:10.5pt,font:zh-serif,weight:"regular",where:left,sticky:false,above:5pt,below:5pt)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:where==left)
    align(where,c)
  })
  front(meta.title,size:18pt,font:zh-strong,weight:"bold",where:center,sticky:true,above:10pt,below:10pt)
  if people.len()>0 {front(byline(),size:12pt,where:center,sticky:true)}
  if orgs.len()>0 {front(affiliations(),where:center,sticky:true)}
  if named and has(m("affiliation_addresses")) {front(m("affiliation_addresses"))}
  if has(s("abstract")) {front([#text(font:zh-strong)[摘要：]#s("abstract")])}
  if meta.keywords_list.len()>0 {front([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")])}
  if has(m("classification")) or has(m("document_code")) {
    front([
      #if has(m("classification")) {[中图分类号：#m("classification")　]}
      #if has(m("document_code")) {[文献标识码：#m("document_code")]}
    ])
  }
  if has(m("title_en")) {front(m("title_en"),size:14pt,font:latin-serif,weight:"bold",where:center,sticky:true)}
  if people.any(a=>has(a.at("name_en",default:""))) {front(byline(en:true),font:latin-serif,where:center,sticky:true)}
  if orgs.any(n=>english(n)!=none) {front(affiliations(en:true),font:latin-serif,where:center)}
  if has(s("abstract-en")) {front([#strong[Abstract:] #s("abstract-en")],font:latin-serif)}
  if meta.keywords_en_list.len()>0 {front([#strong[Keywords:] #meta.keywords_en_list.join("; ")],font:latin-serif)}
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading:set par(first-line-indent:0pt,leading:6pt,justify:false)
  show heading:set block(sticky:true,above:6pt,below:6pt)
  set math.equation(numbering:"(1)",supplement:[式])
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show figure.caption:set align(center)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top)
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  if has(s("body")) {s("body")}
  if has(s("appendix")) {
    let appendix-content = s("appendix")
    context {
      let heading-before = counter(heading).get()
      let image-before = counter(figure.where(kind:image)).get()
      let table-before = counter(figure.where(kind:table)).get()
      let equation-before = counter(math.equation).get()
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        let appendix-number(..nums) = {
          let ns = nums.pos()
          if ns.len() == 1 { "附录 "+numbering("A",ns.first()) }
          else { numbering("A.1",..ns) }
        }
        let appendix-item-number(n) = numbering("A",calc.max(1,counter(heading).get().first()))+str(n)
        set heading(numbering:appendix-number,supplement:[附录])
        set figure(numbering:appendix-item-number)
        show figure.where(kind:image):set figure(numbering:appendix-item-number)
        show figure.where(kind:table):set figure(numbering:appendix-item-number)
        set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show math.equation.where(block:true):set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show heading.where(level:1): h=>{
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          h
        }
        let appendix-children=appendix-content.fields().at("children",default:(appendix-content,))
        if not appendix-children.any(x=>x.func()==heading and x.fields().at("depth",default:0)==1) {
          heading(numbering:none)[附录 A]
        }
        appendix-content
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
  if named and has(s("acknowledgements")) {heading(numbering:none)[致谢];s("acknowledgements")}
  let refs=if has(s("bibliography")) {s("bibliography")}else{s("bib_manual")}
  if has(refs) {
    block(width:100%,sticky:true,above:8pt,below:6pt,text(font:zh-strong,size:11pt,weight:"bold")[参考文献])
    set par(justify:false)
    render-bib(refs,size:10.5pt,leading:4.5pt,entry-spacing:4.5pt)
  }
  if named {
    if has(m("funding")) {front([#strong[基金项目：]#m("funding")])}
    if has(m("first_author_bio")) {front([#strong[第一作者简介：]#m("first_author_bio")])}
    let first=people.at(0,default:none)
    if has(m("first_author_contact")) {front([#strong[第一作者联系方式：]#m("first_author_contact")])}
    else if first!=none and has(first.at("email",default:"")) {front([#strong[第一作者电子邮箱：]#first.email])}
    let corresponding=people.filter(a=>a.at("corresponding",default:false)).map(a=>[
      #a.name#if has(a.at("email",default:"")) {[，E-mail: #a.email]}
    ]).join("；")
    if has(m("corresponding_contact")) {front([#strong[通信作者：]#m("corresponding_contact")])}
    else if has(corresponding) {front([#strong[通信作者：]#corresponding])}
  }
}
