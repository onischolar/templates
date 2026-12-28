#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults.with(continued:(none,[续表],[续表]),repeat-caption:true,mark-first:true)
  show: oni-figures.with(translated:(image:[Figure],table:[Table]),layout:p=>{
    let caption=block(width:100%,sticky:p.above,{
      set par(first-line-indent:0pt,justify:false)
      align(left,p.captions)
      if p.above{v(4pt)}
    })
    if p.above{p.words;caption;p.body}else{p.body;caption}
    if p.note!=none{block(width:100%,above:2pt,align(left,text(size:9pt,p.note)))}
    p.footnotes
  })
  let get(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let signed=not meta.is_blind
  let authors=if signed{meta.authors}else{()}
  let raw=authors.map(a=>a.affiliation_list).flatten().filter(u=>has(u.name))
  let units=raw.dedup(key:u=>u.name)
  let eng(u)=raw.find(x=>x.name==u.name and has(x.at("name_en",default:"")))
  let ids(a,en:false)=a.affiliation_list.filter(u=>has(u.name) and (not en or eng(u)!=none)).map(u=>units.position(x=>x.name==u.name)+1).dedup().sorted().map(str)
  let marked(a)=has(get("corresponding_index")) and str(get("corresponding_index")).split(regex("[,，;； ]+")).contains(str(authors.position(x=>x==a)+1))
  let names(en:false)=authors.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:"")
    if has(n){
      let marks=ids(a,en:en).join(",")+if marked(a){"*"}else{""}
      [#n#if has(marks){super(marks)}]
    }
  }).filter(has).join(if en{[, ]}else{[，]})
  let addresses(en:false)=units.enumerate().filter(((i,u))=>not en or eng(u)!=none).map(((i,u))=>[
    #(i+1). #if en{eng(u).name_en}else{u.name}
  ]).join(if en{[; ]}else{[；]})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:25.4mm,y:25.4mm),numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8.7pt,spacing:8.7pt,justify:true)
  let para(c,font:zh-serif,sz:11pt,weight:"regular",gap:4pt)=if has(c){
    block(width:100%,above:gap,below:gap,{
      set text(font:font,size:sz,top-edge:sz,bottom-edge:0pt,weight:weight)
      set par(first-line-indent:0pt,leading:sz*.725,spacing:sz*.725,justify:true)
      align(left,c)
    })
  }
  let structured(en:false)={
    let supplied=s(if en{"abstract-en"}else{"abstract"})
    if has(supplied){supplied}else if get("article_type")!="review"{
      let suffix=if en{"_en"}else{""}
      let fields=("purpose","method","result","conclusion")
      let labels=if en{("Background and Aims:","Methods:","Results:","Conclusion:")}else{("背景与目的：","方法：","结果：","结论：")}
      for (i,k) in fields.enumerate(){
        let value=get("abstract_"+k+suffix)
        if has(value){parbreak();[#strong(labels.at(i)) #value]}
      }
    }
  }
  if signed{
    let items=()
    if has(get("funding")){items.push([#strong[基金项目：]#get("funding")])}
    if has(get("author_profile")){items.push([#strong[作者简介：]#get("author_profile")])}
    if has(get("corresponding")){items.push([#strong[通信作者：]#get("corresponding")])}
    else{
      for a in authors.filter(a=>marked(a) and has(a.at("email",default:none))){items.push([#strong[通信作者：]#a.name，Email: #a.email])}
    }
    if has(get("contact_address")){items.push([#strong[联系地址：]#get("contact_address")])}
    if items.len()>0{
      let notes=block(width:100%,{
        set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
        set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
        line(length:30%,stroke:.5pt)
        for it in items{block(width:100%,it)}
      })
      context if measure(notes,width:159mm).height < 160pt{place(bottom,float:true,clearance:8pt,notes)}else{notes}
    }
  }
  para(meta.title,font:zh-strong,sz:18pt,weight:"bold",gap:6pt)
  para(names(),sz:12pt)
  if has(addresses()){para([( #addresses() )],sz:10.5pt)}
  let cn=structured()
  if has(cn){para([#strong[摘要：]#cn])}
  if meta.keywords_list.len()>0{para([#strong[关键词：]#meta.keywords_list.join("；")])}
  if has(get("classification")){para([中图分类号：#get("classification")],sz:10.5pt)}
  para(get("title_en"),font:latin-serif,sz:15pt,weight:"bold",gap:6pt)
  para(names(en:true),font:latin-serif,sz:12pt)
  if has(addresses(en:true)){para([(#addresses(en:true))],font:latin-serif,sz:10.5pt)}
  let english=structured(en:true)
  if has(english){para([#strong[Abstract: ]#english],font:latin-serif)}
  if meta.keywords_en_list.len()>0{para([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  set heading(numbering:"1.1",supplement:[节])
  show heading:set text(font:zh-strong,size:12pt,top-edge:12pt,bottom-edge:0pt)
  show heading:set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:false)
  show heading:set block(above:8.7pt,below:8.7pt,sticky:true)
  show heading.where(level:1):set text(size:14pt,top-edge:14pt)
  set figure(numbering:"1",gap:4pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(size:10.5pt,top-edge:10.5pt,bottom-edge:0pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show figure.caption:set align(left)
  show figure:set block(above:8.7pt,below:8.7pt)
  set table(align:left+top)
  show table.cell:set text(size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  show table.cell:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show footnote.entry:set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  s("body")
  if signed and has(s("acknowledgements")){para([#strong[志谢：]#s("acknowledgements")])}
  if signed and has(get("ethics")){para([#strong[伦理审批：]#get("ethics")])}
  if signed and has(get("contribution")){para([#strong[作者贡献声明：]#get("contribution")])}
  if signed and has(get("conflict")){para([#strong[利益冲突：]#get("conflict")])}
  if has(s("bibliography")) or has(s("bib_manual")){
    block(width:100%,above:8.7pt,below:8.7pt,sticky:true,strong[参考文献])
    render-bib(s("bibliography"),size:10.5pt,leading:5.25pt,entry-spacing:5.25pt,hanging-indent:1.5em)
  }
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
}
