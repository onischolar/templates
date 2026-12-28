#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  let get(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let has(c)=c not in (none,"",[],[ ])
  let authors=if meta.is_blind{()}else{meta.authors}
  let raw=authors.map(a=>a.affiliation_list).flatten().filter(u=>has(u.name))
  let units=raw.dedup(key:u=>u.name)
  let en-unit(u)=raw.find(x=>x.name==u.name and has(x.at("name_en",default:"")))
  let ids(a,en:false)=a.affiliation_list.filter(u=>has(u.name) and (not en or en-unit(u)!=none)).map(u=>str(units.position(x=>x.name==u.name)+1)).dedup()
  let names(en:false)=authors.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:"")
    if has(n){[#n#if units.len()>1 and ids(a,en:en).len()>0{super(ids(a,en:en).join(","))}]}
  }).filter(has).join([, ])
  let address(en:false)=units.enumerate().filter(((i,u))=>not en or en-unit(u)!=none).map(((i,u))=>[
    #if units.len()>1{[#(i+1). ]}
    #if en{en-unit(u).name_en}else{u.name}
  ]).join(if en{[; ]}else{[；]})
  let frame=(paper:"a4",margin:(x:17mm,y:19mm),numbering:"1",number-align:right+bottom)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(..frame,columns:2)
  set columns(gutter:20pt)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6.5pt,spacing:6.5pt,justify:true)
  let row(c,fs:10pt,face:zh-serif,pitch:16pt,gap:2pt,weight:"regular",inset:0pt,sticky:false)=if has(c){
    block(width:100%,inset:(left:inset),above:gap,below:gap,sticky:sticky,{
      set text(font:face,size:fs,top-edge:fs,bottom-edge:0pt,weight:weight)
      set par(first-line-indent:0pt,leading:calc.max(1pt,pitch - fs),spacing:calc.max(1pt,pitch - fs),justify:true)
      align(left,c)
    })
  }
  let front={
    row(meta.title,fs:19pt,face:zh-strong,pitch:26pt,gap:7pt,weight:"bold",sticky:true)
    row(names(),fs:12pt,face:zh-kai,pitch:18pt,gap:7pt,sticky:true)
    if has(slot("abstract")){row([#text(font:zh-strong)[摘　要：]#slot("abstract")],face:zh-kai,pitch:15.4pt,inset:27mm)}
    if meta.keywords_list.len()>0{row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],face:zh-kai,pitch:15.4pt,inset:27mm)}
    if has(get("classification")) or has(get("document_code")){
      row([#if has(get("classification")){[#strong[中图分类号：]#get("classification")　　]}#if has(get("document_code")){[#strong[文献标识码：]#get("document_code")]}],inset:27mm)
    }
    row(get("title_en"),fs:12pt,face:latin-serif,pitch:17pt,gap:5pt,weight:"bold",inset:27mm,sticky:true)
    row(names(en:true),fs:10pt,face:latin-serif,inset:27mm,pitch:14pt)
    row(address(en:true),fs:9pt,face:latin-serif,inset:27mm,pitch:13.5pt)
    if has(slot("abstract-en")){row([#strong[Abstract: ]#slot("abstract-en")],fs:10pt,face:latin-serif,inset:27mm,pitch:15.4pt)}
    if meta.keywords_en_list.len()>0{row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],fs:10pt,face:latin-serif,inset:27mm,pitch:15.4pt)}
  }
  let notes=()
  let dates=(("received","收稿日期"),("revised","修回日期"),("accepted","录用日期")).filter(((k,_))=>has(get(k))).map(((k,l))=>[#strong[#l：]#get(k)])
  if dates.len()>0{notes.push(dates.join([；]))}
  if not meta.is_blind{
    for (k,l) in (("funding","基金项目"),("author_profile","作者简介"),("corresponding","通信作者"),("contact_address","联系方式")){
      if has(get(k)){notes.push([#strong[#l：]#get(k)])}
    }
    if has(address()){notes.push([#strong[作者单位：]#address()])}
    for a in authors.filter(a=>has(a.at("email",default:""))){notes.push([#a.name　E-mail: #a.email])}
  }
  let note-body=if notes.len()>0{
    line(length:25%,stroke:.5pt)
    for n in notes{row(n,fs:8pt,pitch:12pt,gap:1pt)}
  }
  context{
    let w=498.9pt
    if measure(front,width:w).height+measure(note-body,width:w).height < 625pt{
      place(top,scope:"parent",float:true,clearance:10pt,front)
      if notes.len()>0{place(bottom,scope:"parent",float:true,clearance:7pt,note-body)}
    }else{
      set page(..frame,columns:1)
      if notes.len()>0 and measure(note-body,width:w).height < 140pt{
        place(bottom,float:true,clearance:7pt,note-body)
        front
      }else{front;note-body}
    }
  }
  show footnote.entry:set text(font:zh-serif,size:8.5pt,top-edge:8.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.25pt,spacing:4.25pt)
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(size:11.5pt,top-edge:11.5pt)
  show heading:set par(first-line-indent:0pt,leading:6.5pt,justify:false)
  show heading:set block(above:6.5pt,below:6.5pt,sticky:true)
  set figure(numbering:"1",gap:4pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(size:9pt,top-edge:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(center,c))
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top)
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  slot("body")
  if not meta.is_blind and has(slot("acknowledgements")){row([致谢：#slot("acknowledgements")],fs:10.5pt)}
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
  if has(slot("bibliography")) or has(slot("bib_manual")){
    block(width:100%,above:7pt,below:4pt,sticky:true,text(font:zh-strong,size:10.5pt)[参考文献：])
    render-bib(slot("bibliography"),size:9pt,leading:4.5pt,hanging-indent:1.5em)
  }
}
