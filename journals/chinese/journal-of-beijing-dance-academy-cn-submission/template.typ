#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  let other-style = meta.at("style", default: none) not in (none, "", "https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E4%B8%AD%E5%9B%BD%E7%A4%BE%E4%BC%9A%E7%A7%91%E5%AD%A6/%E4%B8%AD%E5%9B%BD%E7%A4%BE%E4%BC%9A%E7%A7%91%E5%AD%A6.csl")
 show: oni-academic-defaults
 set page(paper:"a4",margin:(x:90pt,y:72pt),header:none,footer:none,numbering:none)
 set text(font:zh-serif,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt,lang:"zh")
 set par(first-line-indent:(amount:2em,all:true),leading:9pt,spacing:9pt,justify:true)
 let kai=zh-kai.slice(3)+zh-kai.slice(0,3)
 let latin=latin-serif
 let ok(x)=x!=none and x!="" and x!=[]
 let m(x)=meta.at(x,default:none)
 let s(x)=slots.at(x,default:[])
 let f(x,z,font:zh-serif,bold:false)=text(font:font,size:z,top-edge:z,bottom-edge:0pt,weight:if bold{"bold"}else{"regular"},x)
 let mid(x,after:0pt)=block(width:100%,sticky:true,below:after,{
  set par(first-line-indent:0pt,justify:false)
  align(center,x)
 })
 let marks=<bda-note-mark>
 let fid(x)=label("bda-note-"+str(query(selector(marks).before(x.location(),inclusive:false)).len()+1))
 let ref-dest(b)=if b.func()==link and repr(b.dest).starts-with("<oni-ref-"){(b.dest,)}
  else if b.has("children"){b.children.map(ref-dest).flatten().dedup()}
  else if b.has("body"){ref-dest(b.body)}
  else{()}
 let mark-number(p)={
  let page=p.location().page()
  let n=query(selector(marks).before(p.location(),inclusive:false)).filter(v=>v.location().page()==page).len()+1
  numbering("①",n)
 }
 let note-body(b)=if b.func()==footnote{[#h(.4em)#note-body(b.body)]}
  else if b.has("children"){b.children.map(note-body).join()}
  else{b}
 set footnote.entry(separator:line(length:31%,stroke:.38pt),clearance:6pt,gap:2.3pt,indent:0pt)
 show footnote.entry:e=>context {
  let p=query(marks).find(x=>x.value.at==e.note.location())
  let id=e.note.numbering
  set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  if p!=none{
   let before=query(selector(marks).before(p.location(),inclusive:false)).map(x=>x.value.dest).flatten()
   let first=if other-style {()} else {p.value.dest.filter(x=>x not in before)}
   f([#metadata(none)#fid(p)#for x in first{[#metadata(none)#x]}#link(p.location(),mark-number(p))#h(.45em)#note-body(e.note.body)],9pt)
  }
  else{f([#if id!=" "{[#{if id!=none{numbering(id,1)}}#h(.35em)]}#note-body(e.note.body)],9pt)}
 }
 let people=if meta.is_blind{()}else{meta.authors}
 set document(title:meta.at("title",default:""),author:people.map(a=>a.name))
 let al(a)=a.affiliation_list.filter(u=>ok(u.name))
 let zh-unit=people.map(al).flatten().map(u=>u.name).dedup()
 let en-unit=people.map(al).flatten().filter(u=>ok(u.at("name_en",default:none))).fold((),(r,u)=>if r.any(v=>v.name==u.name){r}else{r+(u,)}).map(u=>u.name_en)
 let bio=if ok(m("bios")){m("bios").split("|").map(str.trim)}else{()}
 let title=meta.title
 if not meta.is_blind and ok(m("research_project")){title += footnote(numbering:_=>"*",[【科研项目】#m("research_project")])}
 mid(f(title,22pt,bold:true),after:if ok(m("subtitle")){4pt}else{19.5pt})
 if ok(m("subtitle")){mid(f(m("subtitle"),18pt,bold:true),after:19.5pt)}
 if people.len()>0{
  mid(f(people.enumerate().map(((i,a))=>{
   let named=()
   if i==0 and ok(m("received_date")){named+=([【收稿时期】#m("received_date")],)}
   if ok(bio.at(i,default:none)){named+=([【作者简介】#bio.at(i)],)}
   if i==0 and ok(m("funding")){named+=([【基金项目】#m("funding")],)}
   let flag=if people.len()==1{" "}else{str(i+1)}
   [#a.name#if named.len()>0{footnote(numbering:_=>flag,named.join(linebreak()))}]
  }).join("　"),14pt,font:kai,bold:true),after:4pt)
  if zh-unit.len()>0{mid(f([（#zh-unit.join("；")）],10.5pt),after:19.5pt)}
 }
 let small(label,body,en:false)=if ok(body){
  set par(first-line-indent:(amount:18pt,all:true),leading:4.5pt,spacing:4.5pt)
  par(f([#label#body],9pt,font:if en{latin}else{kai},bold:en))
 }
 small([【内容摘要】],s("abstract"))
 small([【关键词】],meta.keywords_list.join("；"))
 if ok(m("title_en")){v(19.5pt);mid(f(m("title_en"),14pt,font:latin,bold:true),after:19.5pt)}
 let engl=people.filter(a=>ok(a.at("name_en",default:none))).map(a=>a.name_en)
 if engl.len()>0{mid(f(engl.join(", "),12pt,font:latin,bold:true),after:4pt)}
 if en-unit.len()>0{mid(f([( #en-unit.join("; ") )],10.5pt,font:latin),after:19.5pt)}
 small([Abstract: ],s("abstract-en"),en:true)
 small([Key words: ],meta.keywords_en_list.join("; "),en:true)
 if ok(s("abstract-en")) or meta.keywords_en_list.len()>0{v(19.5pt)}
 let sec=(counter("bda-h1"),counter("bda-h2"),counter("bda-h3"),counter("bda-h4"))
 show heading:item=>{
  let j=calc.min(item.level,4)-1
  let title=item.body
  let unnumbered=j==0 and title==[结语]
  if not unnumbered{sec.at(j).step()}
  for a in sec.slice(j+1){a.update(0)}
  context {
   let label=if unnumbered{[]}else{sec.at(j).display(("一、","（一）","1.","（1）").at(j))}
   if j==0{v(4pt);mid(f([#label#title],14pt,bold:true),after:6pt)}
   else{block(width:100%,above:5pt,below:4pt,sticky:true,pad(left:if j==3{31.5pt}else{21pt},f([#label#title],10.5pt,bold:true)))}
  }
 }
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):set figure.caption(position:top)
 set figure.caption(separator:[. ])
 show figure.caption:set align(center)
 show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
 {
  show footnote:n=>context {
   [#metadata((at:n.location(),dest:ref-dest(n.body))) <bda-note-mark>]
   let p=query(marks).find(m=>m.value.at==n.location())
   if p!=none{
    let dest=if query(fid(p)).len()>0{fid(p)}else{n.location()}
    super(link(dest,mark-number(p)))
   }
  }
  s("body")
  if ok(s("appendix")){mid(f([附录],14pt,bold:true));s("appendix")}
  if not meta.is_blind and "acknowledgements" in slots{slots.acknowledgements}
 }
  let manual-bib = slots.at("bib_manual", default:none)
  if other-style and (slots.bib_entries.len() > 0 or manual-bib not in (none, [], [ ], "")) {
    parbreak()
    slots.at("bibliography", default:none)
  } else if not other-style and manual-bib not in (none, [], [ ], "") {
    let bib-lang = meta.at("lang", default: "zh-CN")
    let review-note = if bib-lang in ("zh-TW", "zh-HK", "zh-Hant") { [手錄文獻只在完整核對稿中顯示，不屬於正式投稿正文；該刊依注釋體例排引文。] }
      else if bib-lang.starts-with("zh") { [手录文献只在完整核对稿中显示，不属于正式投稿正文；该刊依注释体例排引文。] }
      else { [Handwritten references are shown only in the complete checking copy, not in the note-style submission.] }
    block(width: 100%, above: 6pt, below: 6pt, review-note)
    if meta.at("output_part", default: "complete") == "complete" { slots.at("bib_manual", default: none) }
  }
}
