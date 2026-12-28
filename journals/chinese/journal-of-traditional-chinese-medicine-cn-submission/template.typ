#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind { (("ethics", meta.at("anonymous_ethics", default: "")), ("data-availability", meta.at("anonymous_data_availability", default: ""))).filter(x => x.last() != "").fold(slots, (acc, pair) => acc + ((pair.first()): text(pair.last()))) } else { slots }
 show:oni-academic-defaults
 let get(k,default:"")=meta.at(k,default:default)
 let has(k)=slots.at(k,default:none) not in (none,[],[ ],"")
 let authors=if meta.is_blind{()}else{meta.authors}
 let all-units=authors.map(a=>a.affiliation_list).flatten().filter(u=>u.name not in ("",none))
 let units=all-units.map(u=>u.name).dedup()
 let en-unit(n)=all-units.find(u=>u.name==n and u.at("name_en",default:"") not in ("",none))
 let en-name(a)=a.at("name_en",default:"")
 let ci=get("corresponding_index",default:none)
 let corr=if ci!=none and ci>=1 and ci<=authors.len(){authors.at(int(ci)-1)}else{authors.find(a=>a.at("corresponding",default:false))}
 let song=latin-serif+zh-serif
 let sans=zh-strong
 let kai=zh-kai
 let fang=zh-fangsong
 let size=10.3pt
 let pitch=16.2pt
 let lead=pitch - size
 let w=182mm
 let byline(english:false)=authors.filter(a=>not english or en-name(a) not in ("",none)).map(a=>{
  let ids=a.affiliation_list.map(u=>units.position(n=>n==u.name)).filter(n=>n!=none).map(n=>str(n+1)).dedup()
  [#if english{en-name(a)}else{a.name}#if (units.len()>1 and ids.len()>0) or (corr!=none and a==corr){super([#if units.len()>1{ids.join(",")}#if corr!=none and a==corr{text("✉")}])}]
 }).join(if english{[, ]}else{[　]})
 let plain(b,fs:size,face:song,weight:"regular",style:"normal",where:left,gap:lead)=if b not in (none,[],[ ],""){
  block(width:100%,above:gap,below:gap,align(where,{
   set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:where==left)
   text(font:face,size:fs,top-edge:fs,bottom-edge:0pt,weight:weight,style:style,b)
  }))
 }
 let private(label,k)=if not meta.is_blind and get(k) not in ("",none){plain([#label#get(k)],fs:7.8pt,gap:3pt)}
 set document(title:meta.title,author:authors.map(a=>a.name))
 let head=context{
  set text(font:song,size:8.8pt)
  let number=[·#counter(page).display("1")·]
  let journal=[中医杂志　 Journal of Traditional Chinese Medicine]
  grid(columns:(1fr,auto,1fr),
   align(left,if calc.even(counter(page).get().first()){number}else{[]}),journal,
   align(right,if calc.odd(counter(page).get().first()){number}else{[]}))
  line(length:100%,stroke:.5pt)
 }
 let frame=(width:216mm,height:303mm,margin:(x:17mm,top:40mm,bottom:24mm),header:head,header-ascent:12mm,footer:none,numbering:none)
 set page(..frame,columns:2)
 set columns(gutter:7.5mm)
 set text(font:song,size:size,lang:"zh",top-edge:size,bottom-edge:0pt)
 set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
 set heading(numbering:"1.1")
 show heading:h=>block(width:100%,above:lead,below:lead,sticky:true,{
  set par(first-line-indent:0pt,leading:lead)
  set text(font:if h.level==3{kai}else{sans},size:size,weight:if h.level<=2{"bold"}else{"regular"})
  h
 })
 show ref:r=>if r.element!=none and r.element.func()==heading and r.element.numbering==none{link(r.target,r.element.body)}else{r}
 set footnote.entry(separator:line(length:36mm,stroke:.45pt),clearance:10pt,gap:4pt,indent:0pt)
 show footnote.entry:set text(size:8pt,top-edge:8pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
 show footnote.entry:e=>block(breakable:true,inset:(bottom:12pt),e)
 let front=block(width:100%,{
  if get("section") not in ("",none){plain(get("section"),fs:17.6pt,face:zh-kai,where:right)}
  plain(meta.title,fs:20.5pt,face:song,weight:"bold",gap:12pt)
  if get("subtitle") not in ("",none){plain([——#get("subtitle")],fs:15.7pt,face:kai,where:right)}
  if authors.len()>0{
   plain(byline(),fs:11.8pt,face:kai,gap:8pt)
   plain(units.enumerate().map(((i,u))=>if units.len()>1{[#(i+1). #u]}else{u}).join([；]),fs:8.8pt,face:song,gap:3pt)
  }
  if has("abstract"){plain([#text(font:zh-sans,weight:"bold")[［摘要］] #slots.abstract],face:kai)}
  if meta.keywords_list.len()>0{plain([#strong[［关键词］] #meta.keywords_list.join("；")],face:kai)}

 })
 let notes=if not meta.is_blind and (get("funding") not in ("",none) or get("author_bio") not in ("",none) or get("corresponding_bio") not in ("",none) or corr!=none or authors.any(a=>a.at("email",default:"") not in ("",none))){
  block(width:100%,{
   line(length:36mm,stroke:.45pt)
   private([基金项目：],"funding")
   private([作者简介：],"author_bio")
   private([通讯作者：],"corresponding_bio")
   if corr!=none and corr.at("email",default:"") not in ("",none){plain([通讯作者：#corr.name，#corr.email],fs:7.8pt,gap:3pt)}
   for a in authors{if a!=corr and a.at("email",default:"") not in ("",none){plain([#a.name：#a.email],fs:7.8pt,gap:3pt)}}
  })
 }else{[]}
 context{
  if measure(front,width:w).height+measure(notes,width:w).height>650pt{
   set page(..frame,columns:1)
   front
   notes
  }else{
   place(top,scope:"parent",float:true,clearance:8pt,front)
   if notes!=[]{place(bottom,scope:"parent",float:true,clearance:8pt,notes)}
  }
 }
 set figure(numbering:"1",gap:5pt)
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:image):set figure.caption(position:bottom)
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):f=>{
  set figure.caption(position:top)
  show block:set block(breakable:true)
  f
 }
 set figure.caption(separator:h(.65em))
 show figure.caption:c=>block(width:100%,sticky:c.position==top,align(center,{
  set text(font:song,size:8.8pt,weight:"bold")
  set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
  c
 }))
 show figure:set block(above:10pt,below:10pt)
 set table(align:left+top,inset:(x:2.5pt,y:2.5pt),fill:none,stroke:(_,y)=>(top:if y==0{.75pt},bottom:if y==0{.5pt}))
 show table.cell:set par(first-line-indent:0pt,justify:false,leading:3.5pt,spacing:3.5pt)
 show table:set text(size:8.8pt)
 set math.equation(numbering:"(1)",supplement:[式])
 show math.equation.where(block:true):set block(above:lead,below:lead)
 slots.at("body",default:[])
 if has("ethics"){heading(numbering:none)[伦理声明];slots.ethics}
 if has("data-availability"){heading(numbering:none)[数据可用性];slots.at("data-availability")}
 if not meta.is_blind and has("author-contributions"){heading(numbering:none)[作者贡献];slots.at("author-contributions")}
 if not meta.is_blind and has("competing-interests"){heading(numbering:none)[利益冲突];slots.at("competing-interests")}
 if not meta.is_blind and has("acknowledgements"){heading(numbering:none)[致谢];slots.acknowledgements}
 if has("bibliography") or slots.at("bib_entries",default:()).len()>0{
  block(width:100%,sticky:true,above:lead,below:lead,align(left,text(font:zh-sans,size:9.7pt,weight:"bold")[参考文献]))
  render-bib(slots.at("bibliography",default:[]),size:8.8pt,hanging-indent:15pt,leading:4pt,entry-spacing:4pt)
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
 if has("appendix"){ render-appendix(slots.appendix) }
 let en=block(width:100%,{
  if get("title_en") not in ("",none){plain(get("title_en"),fs:10.3pt,face:latin-serif,weight:"bold")}
  if authors.any(a=>en-name(a) not in ("",none)){plain(byline(english:true),face:latin-serif,weight:"bold",gap:3pt)}
  let eu=units.enumerate().map(((i,u))=>{let e=en-unit(u);if e==none{[]}else{[#if units.len()>1{[#(i+1). ]}#e.name_en]}}).filter(x=>x!=[])
  if eu.len()>0{plain(eu.join([；]),face:latin-serif,fs:8.8pt,gap:3pt)}
  if has("abstract-en"){plain([#strong[ABSTRACT]　#slots.at("abstract-en")],face:latin-serif)}
  if meta.keywords_en_list.len()>0{plain([#strong[Keywords]　#meta.keywords_en_list.join("; ")],face:latin-serif)}
 })
 if has("abstract-en") or get("title_en")!="" or meta.keywords_en_list.len()>0{
  context{
   if measure(en,width:w).height>640pt{set page(..frame,columns:1);en}else{place(bottom,scope:"parent",float:true,clearance:8pt,en)}
  }
 }
}
