#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures.with(translated:(image:[Figure],table:[Table]),layout:p=>{
    let cap=block(width:100%,sticky:p.above,{
      set text(font:zh-serif,size:8pt,top-edge:8pt)
      set par(first-line-indent:0pt,leading:4.5pt,justify:false)
      set align(center)
      show block:set align(center)
      show figure.caption:set align(center)
      show figure.caption:set text(weight:"bold")
      p.captions
    })
    if p.above{p.words;cap;align(center,p.body)}else{align(center,p.body);cap}
    if p.note!=none{block(width:100%,above:2pt,align(left,text(size:9pt,p.note)))}
    p.footnotes
  })
  let get(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ])
  let authors=if meta.is_blind{()}else{meta.authors}
  let raw=authors.map(a=>a.affiliation_list).flatten().filter(u=>has(u.name))
  let units=raw.dedup(key:u=>u.name)
  let en-unit(u)=raw.find(x=>x.name==u.name and has(x.at("name_en",default:"")))
  let ids(a,en:false)=a.affiliation_list.filter(u=>has(u.name) and (not en or en-unit(u)!=none)).map(u=>str(units.position(x=>x.name==u.name)+1)).dedup()
  let is-contact(a)=has(get("corresponding_index")) and str(authors.position(x=>x==a)+1)==str(get("corresponding_index"))
  let names(en:false)=authors.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:"")
    if has(n){[#n#if ids(a,en:en).len()>0{super(ids(a,en:en).join(","))}#if is-contact(a){super[†]}]}
  }).filter(has).join(if en{[, ]}else{[，]})
  let address(en:false)=units.enumerate().filter(((i,u))=>not en or en-unit(u)!=none).map(((i,u))=>[
    #if units.len()>1{[#(i+1). ]}
    #if en{en-unit(u).name_en}else{u.name}
  ]).join(if en{[; ]}else{[；]})
  let frame=(paper:"a4",margin:(left:48pt,right:48pt,top:54pt,bottom:54pt),numbering:"1",number-align:center+bottom)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(..frame,columns:2)
  set columns(gutter:12pt)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.5pt,spacing:5.5pt,justify:true)
  let row(c,fs:9pt,face:zh-serif,where:left,gap:2.5pt,pitch:14.5pt,inset:0pt,weight:"regular")=if has(c){
    block(width:100%,above:gap,below:gap,inset:(x:inset),{
      set text(font:face,size:fs,top-edge:fs,bottom-edge:0pt,weight:weight)
      set par(first-line-indent:0pt,leading:calc.max(1pt,pitch - fs),spacing:calc.max(1pt,pitch - fs),justify:where==left)
      align(where,c)
    })
  }
  let structured(en:false)={
    let fields=if en{(("purpose","Objective"),("method","Methods"),("result","Results"),("conclusion","Conclusion"))}else{(("purpose","目的"),("method","方法"),("result","结果"),("conclusion","结论"))}
    fields.filter(((k,l))=>has(get("abstract_"+k+if en{"_en"}else{""}))).map(((k,l))=>[#strong(l) #get("abstract_"+k+if en{"_en"}else{""})]).join([　])
  }
  let front={
    if has(get("article_type")){row([·#get("article_type")·],fs:12pt,face:zh-strong,gap:7pt)}
    row(meta.title,fs:22pt,face:zh-strong,weight:"bold",gap:12pt,pitch:27pt)
    if has(names()){row(names(),fs:10pt,face:zh-kai,gap:7pt,pitch:14.5pt)}
    if has(slot("abstract")) or has(structured()){
      row([#strong[摘要：]#slot("abstract") #structured()],fs:8.5pt,pitch:13.5pt)
    }
    if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")],fs:8.5pt,pitch:13.5pt)}
    if has(get("classification")) or has(get("document_code")){
      row([
        #if has(get("classification")){[#strong[中图分类号：]#get("classification")　]}
        #if has(get("document_code")){[#strong[文献标志码：]#get("document_code")]}
      ],fs:7.5pt,pitch:12pt)
    }
    if has(get("title_en")) or has(names(en:true)) or has(address(en:true)){
      row([
        #strong(get("title_en")) #if has(names(en:true)){emph(names(en:true))}
        #if has(address(en:true)){[. #emph(address(en:true))]}
      ],fs:9pt,face:latin-serif,gap:4pt,pitch:13.5pt)
    }
    if not meta.is_blind and has(get("corresponding_en")){
      row([#strong[Corresponding author: ]#get("corresponding_en")],fs:9pt,face:latin-serif,pitch:13.5pt)
    }
    if has(slot("abstract-en")) or has(structured(en:true)){
      row([#strong[Abstract: ]#slot("abstract-en") #structured(en:true)],fs:9pt,face:latin-serif,pitch:13.5pt)
    }
    if meta.keywords_en_list.len()>0{row([#strong[Key words: ]#meta.keywords_en_list.join("；")],fs:9pt,face:latin-serif,pitch:13.5pt)}
  }
  let notes=()
  if not meta.is_blind{
    if has(address()){notes.push([#strong[作者单位：]#address()])}
    let dates=(("received","收稿日期"),("accepted","录用日期")).filter(((k,_))=>has(get(k))).map(((k,l))=>[#strong[#l：]#get(k)])
    if dates.len()>0{notes.push(dates.join([　]))}
    for (k,l) in (("funding","基金项目"),("first_author","作者简介"),("corresponding","通讯作者")){
      if has(get(k)){notes.push([#strong[#l：]#get(k)])}
    }
    for a in authors{
      if has(a.at("email",default:"")){notes.push([#a.name　E-mail: #a.email])}
    }
  }
  let note-body=if notes.len()>0{
    line(length:28%,stroke:.5pt)
    for n in notes{row(n,fs:7.5pt,pitch:11.5pt,gap:1pt)}
  }
  context{
    let w=499.3pt
    if measure(front,width:w).height+measure(note-body,width:w).height > 610pt{
      set page(..frame,columns:1)
      if notes.len()>0 and measure(note-body,width:w).height < 170pt{
        place(bottom,float:true,clearance:9pt,note-body)
        front
      }else{front;note-body}
    }else{
      place(top,scope:"parent",float:true,clearance:9pt,front)
      if notes.len()>0{place(bottom,scope:"parent",float:true,clearance:9pt,note-body)}
    }
  }
  set footnote.entry(separator:line(length:30%,stroke:.5pt),clearance:5pt,gap:3pt)
  show footnote.entry:set text(font:zh-serif,size:7.5pt,top-edge:7.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,size:10.5pt,top-edge:10.5pt,weight:"regular")
  show heading.where(level:1):set text(font:zh-strong,size:10.5pt,top-edge:10.5pt,weight:"bold")
  show heading.where(level:2):set text(font:zh-serif,size:10.5pt,top-edge:10.5pt)
  show heading.where(level:3):set text(font:zh-serif,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:5.25pt,justify:false)
  show heading:set block(above:5.6pt,below:5.6pt,sticky:true)
  set figure(numbering:"1",gap:3pt)
  set figure.caption(separator:h(.5em))
  show figure:set block(above:9pt,below:9pt)
  set table(align:left+top)
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  slot("body")
  if not meta.is_blind and has(slot("acknowledgements")){row([致谢：#slot("acknowledgements")],fs:10.5pt,pitch:16pt)}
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
  if has(slot("appendix")){ render-appendix(slot("appendix")) }
  if not meta.is_blind and has(get("conflict")){row([#strong[利益冲突　]#get("conflict")],fs:9pt,pitch:13pt)}
  if has(slot("bibliography")) or has(slot("bib_manual")){
    block(width:100%,above:9pt,below:4pt,sticky:true,text(font:zh-strong,size:12pt)[参考文献])
    render-bib(slot("bibliography"),size:8pt,leading:4.5pt,hanging-indent:1.5em)
  }
  if not meta.is_blind and has(get("contribution")){row([#strong[作者贡献：]#get("contribution")],fs:8.5pt,pitch:12.5pt)}
}
