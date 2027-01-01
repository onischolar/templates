#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let m(k) = meta.at(k,default:none)
  let s(k) = slots.at(k,default:none)
  let has(x) = x != none and x != "" and x != []
  let get(a,k) = a.at(k,default:none)
  let units = authors.map(a=>a.at("affiliation_list",default:())).flatten()
  let names = units.map(u=>get(u,"name")).filter(has).dedup()
  let inds(a) = a.at("affiliation_list",default:()).map(u=>get(u,"name")).filter(n=>n in names).dedup().map(n=>names.position(x=>x==n)+1)
  let correspondents = authors.filter(a=>a.at("corresponding",default:false))
  let shown-corr = if correspondents.len()>0 {correspondents} else if has(m("corresponding_name")) or has(m("corresponding_email")) {()} else {authors.filter(a=>has(get(a,"email"))).slice(0,calc.min(1,authors.filter(a=>has(get(a,"email"))).len()))}
  let contacts = shown-corr.map(a=>[ #a.name#if has(get(a,"email")){[，E-mail：#a.email]}]).filter(has)
  let contact = (
    if has(m("corresponding_name")) and not shown-corr.any(a=>a.name==m("corresponding_name")){[姓名：#m("corresponding_name")]},
    if has(m("corresponding_email")) and not shown-corr.any(a=>get(a,"email")==m("corresponding_email")){[E-mail：#m("corresponding_email")]},
    if has(m("corresponding_phone")){[电话：#m("corresponding_phone")]},
    if has(m("corresponding_address")){[地址：#m("corresponding_address")]},
  ).filter(has)
  let note-items = if named {(
    if has(m("funding")){[基金项目：#m("funding")]},
    if has(m("patent_number")){[专利编号：#m("patent_number")]},
    if contacts.len()>0 {[通讯作者：#contacts.join([；])]},
    if contact.len()>0{[通讯信息：#contact.join([；])]},
  ).filter(has)} else {()}
  let mark(a) = {
    let nums = inds(a).map(str).join(",")
    let star = if a in shown-corr {"*"} else {""}
    if nums+star != "" { super(nums+star) }
  }
  let titleline(content, size:12pt, eng:false, bold:false) = block(width:100%,above:4pt,below:5pt,align(center,text(font:if eng {latin-serif}else{zh-serif},size:size,weight:if bold {"bold"}else{"regular"},content)))
  let phrase(label,content) = if has(content) {block(width:100%,above:3pt,below:3pt,[#strong(label) #content])}
  let abstract(prefix, labels, slot) = {
    let fields = ("objective","methods","results","conclusion")
    let parts = fields.enumerate().filter(((i,k))=>has(m(prefix+k)))
    if has(s(slot)) or parts.len()>0 {
      block(width:100%,above:6pt,below:4pt,{
        strong(if slot=="abstract" {[摘要：]}else{[Abstract: ]})
        if has(s(slot)){s(slot)}
        for (i,k) in parts { [#strong(labels.at(i)) #m(prefix+k) ] }
      })
    }
  }
  show: oni-academic-defaults
  show: oni-figures.with(translated: (image:[Fig.],table:[Table]),layout:p=>{
    if p.above {p.words; p.captions; p.body; if p.note!=none{block(width:100%,above:4pt,p.note)}}
    else {p.body; if p.note!=none{block(width:100%,above:4pt,p.note)}; p.captions}
    p.footnotes
  })
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1")
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt,hyphenate:false)
  set par(first-line-indent:(amount:24pt,all:true),leading:8.7pt,spacing:8.7pt,justify:true)
  set heading(numbering:"1.1")
  show heading.where(level:1):set text(font:zh-sans,size:13pt,weight:"bold")
  show heading.where(level:2):set text(font:zh-sans,size:12pt,weight:"bold")
  show heading.where(level:3):set text(font:zh-serif,size:12pt,weight:"bold")
  show heading.where(level:4):set text(font:zh-serif,size:11pt,weight:"bold")
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show figure.caption:set text(font:zh-serif,size:10pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  show figure.caption:set align(center)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,justify:false)
  set math.equation(numbering:"(1)",number-align:right)
  {
    set par(first-line-indent:0pt,justify:false,leading:5.5pt,spacing:5.5pt)
    titleline([#meta.title#if note-items.len()>0 {footnote(numbering:_=>[],note-items.join(linebreak()));counter(footnote).update(n=>calc.max(0,n - 1))}],size:16pt,bold:true)
    if authors.len()>0{titleline(authors.map(a=>[#a.name#mark(a)]).join([，]))}
    if names.len()>0{titleline([（#names.enumerate().map(((i,n))=>[#(i+1). #n]).join([；])）],size:10.5pt)}
    abstract("abstract_",([目的],[方法],[结果],[结论]),"abstract")
    phrase([关键词：],meta.keywords_list.join([；]))
    if has(m("title_en")){titleline(m("title_en"),size:14pt,eng:true,bold:true)}
    let enauthors = authors.filter(a=>has(get(a,"name_en")))
    if enauthors.len()>0{titleline(enauthors.map(a=>[#a.name_en#mark(a)]).join([, ]),eng:true)}
    let ennames = names.enumerate().map(((i,n))=>{
      let v = units.filter(u=>get(u,"name")==n).map(u=>get(u,"name_en")).filter(has).at(0,default:none)
      if has(v){[#(i+1). #v]}
    }).filter(has)
    if ennames.len()>0{titleline(ennames.join([; ]),size:10.5pt,eng:true)}
    {
      set text(font:latin-serif,lang:"en",size:11pt)
      abstract("abstract_en_",([Objective],[Methods],[Results],[Conclusion]),"abstract-en")
      phrase([Keywords: ],meta.keywords_en_list.join([; ]))
    }
  }
  v(8pt)
  s("body")
  if has(s("figures")){s("figures")}
  if has(s("tables")){s("tables")}
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(supplement:[附录],numbering:(..ns)=>{
      let v=ns.pos()
      if v.len()==1 {[附录 #numbering("A",v.first())]} else {numbering("A.1",..v)}
    })
    let a = s("appendix")
    let pieces = a.fields().at("children",default:(a,))
    let cuts = range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).fields().at("depth",default:1)==1)
    if cuts.len()==0 {
      heading(numbering:none)[附录 A]
      counter(heading).update((1,))
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      set figure(numbering:n=>numbering("A1",1,n))
      set math.equation(numbering:n=>numbering("(A1)",1,n))
      a
    }else{
      for (i,start) in cuts.enumerate(){
        pieces.at(start)
        let end=cuts.at(i+1,default:pieces.len())
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        set figure(numbering:n=>numbering("A1",i+1,n))
        set math.equation(numbering:n=>numbering("(A1)",i+1,n))
        if i==0 {pieces.slice(0,start).join()}
        pieces.slice(start+1,end).join()
      }
    }
  }
  if named and has(s("acknowledgements")){heading(numbering:none,outlined:false)[致谢];s("acknowledgements")}
  if named and has(s("declaration")){heading(numbering:none,outlined:false)[声明];s("declaration")}
  if has(s("bibliography")) or has(s("bib_manual")) {
    heading(numbering:none,outlined:false)[参考文献]
    if has(s("bibliography")){render-bib(s("bibliography"),size:10.5pt,leading:6pt,entry-spacing:6pt)}else{s("bib_manual")}
  }
}
