#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show figure.where(kind: image): it => context {
    let step = text.size + par.leading
    if it.placement == none {
      block(above: step, below: step, it)
    } else {
      set place(clearance: calc.max(step.to-absolute(), place.clearance.to-absolute()))
      it
    }
  }
 show:oni-academic-defaults
 let a=if meta.is_blind{()}else{meta.authors}
 let f(k)=meta.at(k,default:none)
 let s(k)=slots.at(k,default:[])
 let p(v)=v!=none and v!="" and v!=[]
 let z=10.5pt
 let g=4.5pt
 let ser=zh-serif
 let black=zh-strong
 let face(t,x,font:ser,w:"regular")=text(font:font,size:x,top-edge:x,bottom-edge:0pt,weight:w,t)
 let center-line(t,x,font:ser,above:0pt,below:0pt,w:"regular")=block(width:100%,sticky:true,above:above,below:below,{
  set par(first-line-indent:0pt,leading:g,spacing:g,justify:false)
  align(center,face(t,x,font:font,w:w))
 })
 let mapping(k)={
  let out=(:)
  if p(f(k)){
   for l in f(k).split("\n"){
    let x=l.split("=")
    if x.len()>1 and p(x.first()){out.insert(x.first(),x.slice(1).join("="))}
   }
  }
  out
 }
 let titles=mapping("captions_en")
 let cnnotes=mapping("notes_zh")
 let ennotes=mapping("notes_en")
 let cells=mapping("table_keys_en")
 let translations=mapping("translated_refs")
 let units(x)=x.affiliation_list.map(v=>v.name).filter(p).dedup()
 let raw=a.map(x=>x.affiliation_list).flatten()
 let all=raw.map(x=>x.name).filter(p).dedup()
 let number(u)=str(all.position(x=>x==u)+1)
 let english(u)={
  let hit=raw.find(x=>x.name==u and p(x.at("name_en",default:none)))
  if hit!=none{hit.name_en}
 }
 let authors(en:false)={
  let au=if en{a.filter(x=>p(x.at("name_en",default:none)))}else{a}
  let used=au.map(units).flatten().dedup()
  let shown=if en{all.filter(u=>p(english(u)) and u in used)}else{all}
  if au.len()>0{
   let names=au.map(x=>{
    let nums=if all.len()>1{units(x).filter(u=>u in shown).map(number)}else{()}
    let marks=(nums+if x.name==f("corresponding"){("*",)}else{()}).join(",")
    [#if en{x.name_en}else{x.name}#if p(marks){super(marks)}]
   }).join(if en{", "}else{"，"})
   center-line(names,if en{12pt}else{16pt},font:if en{latin-serif}else{zh-fangsong},below:6pt)
  }
  if shown.len()>0{
   let group=shown.map(u=>[#if all.len()>1{number(u)+". "}#if en{english(u)}else{u}]).join(if en{[; ]}else{[；]})
   center-line([( #group )],if en{9pt}else{7.5pt},font:if en{latin-serif}else{ser},below:8pt)
  }
 }
 set document(title:meta.title,author:a.map(x=>x.name))
 set page(paper:"a4",margin:(x:71pt,y:71pt),header:none,footer:none,numbering:none)
 set text(font:ser,size:z,top-edge:z,bottom-edge:0pt,lang:"zh")
 set par(first-line-indent:(amount:21pt,all:true),leading:g,spacing:g,justify:true)
 let hs=(counter("forest-h1"),counter("forest-h2"),counter("forest-h3"),counter("forest-h4"))
 show heading:x=>{
  let i=calc.min(x.level,4)-1
  context{
   let intro=i==0 and hs.first().get().at(0,default:0)==0 and x.body==[引言]
   if not intro{hs.at(i).step()}
   for c in hs.slice(i+1){c.update(0)}
   context{
    let n=hs.slice(0,i+1).map(c=>str(c.get().at(0,default:0))).join(".")
    block(sticky:true,above:8pt,below:5pt,{
     set par(first-line-indent:0pt,justify:false)
     face([#n#h(.6em)#x.body],if i==0{15pt}else{z},font:if i==1{black}else{ser})
    })
   }
  }
 }
 set footnote(numbering:"①")
 set footnote.entry(separator:line(length:29%,stroke:.45pt),clearance:6pt,gap:3.8pt,indent:0pt)
 show footnote.entry:set text(font:ser,size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
 set math.equation(numbering:"（1）")
 let note(k)={
  let cn=cnnotes.at(k,default:none)
  let en=ennotes.at(k,default:none)
  if p(cn) or p(en){block(width:100%,above:3pt,below:4pt,{
   set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
   if p(cn){face([注：#cn],7.5pt)}
   if p(en){if p(cn){linebreak()};face([Note: #en],7.5pt,font:latin-serif)}
  })}
 }
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):set block(breakable:true)
 show figure.caption:x=>context{
  let i=x.counter.get().at(0,default:1)
  let tab=x.kind==table
  let k=(if tab{"表"}else{"图"})+str(i)
  let en=titles.at(k,default:none)
  let s=if tab{10.5pt}else{9pt}
  if not tab{note(k)}
  block(width:100%,sticky:tab,above:4pt,below:5pt,{
   set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
   align(center,{
    face([#k#h(.6em)#x.body],s,font:black)
    if p(en){linebreak();face([#if tab{[Table]}else{[Fig.]} #i#h(.6em)#en],s,font:latin-serif,w:"bold")}
   })
  })
 }
 show figure.where(kind:table):x=>{
  if x.placement==none{block(width:100%,breakable:true,{if x.caption!=none{block(sticky:true,above:0pt,below:x.gap,x.caption)};show block:set block(breakable:true);x.body})}else{x}
  context{note("表"+str(counter(figure.where(kind:table)).get().at(0,default:1)))}
 }
 set table(align:center,stroke:none,inset:(x:3pt,y:2.7pt))
 show table.cell:set text(font:ser,size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
 show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
 let plain(x)=if x.func()==text{x.text}else if x.has("children"){x.children.map(plain).join()}else if x.has("body"){plain(x.body)}else{""}
 show table.cell:c=>{
  let x=c.body
  let en=if c.x==0 or c.y==0{cells.at(plain(x),default:none)}
  if p(en){[ #x#linebreak()#face(en,7.5pt,font:latin-serif) ]}else{c}
 }
 show table:t=>{
  let hd=t.children.at(0,default:none)
  if hd!=none and hd.func()==table.header and not t.children.any(x=>x.func() in (table.hline,table.vline)){
   table(columns:t.columns,align:t.align,inset:t.inset,table.header(table.hline(stroke:.75pt),..hd.children,table.hline(stroke:.42pt)),..t.children.slice(1),table.hline(stroke:.75pt))
  }else{t}
 }
 let field(k,v,en:false)=if p(v){
  set par(first-line-indent:0pt,leading:4.4pt,spacing:4.4pt,justify:true)
  par([#face(k,9pt,font:if en{latin-serif}else{black},w:"bold")#face(v,9pt,font:if en{latin-serif}else{zh-kai})])
 }
 let notevals=if meta.is_blind{()}else{(
  (([收稿日期：]),f("received")),(([修回日期：]),f("revised")),(([基金项目：]),f("funding")),(([第一作者简介：]),f("first_bio")),(([#text("*")通信作者：]),f("corr_bio")),(([引文格式：]),f("selfcite_zh")),(([]),f("selfcite_en"))
 ).filter(x=>p(x.last()))}
 center-line([#meta.title#if notevals.len()>0{footnote(numbering:_=>[],notevals.map(x=>[#x.first()#x.last()]).join(linebreak()))}],22pt,font:black,below:9pt)
 if notevals.len()>0{counter(footnote).update(0)}
 if p(f("clc")){center-line([中图分类号：#f("clc")],9pt,font:black,below:7pt)}
 authors()
 if p(s("abstract")){field([摘 要：],s("abstract"))}
 if meta.keywords_list.len()>0{field([关键词：],meta.keywords_list.join("；"))}
 if p(f("title_en")) or p(s("abstract-en")) or meta.keywords_en_list.len()>0{
  if p(f("title_en")){center-line(f("title_en"),16pt,font:latin-serif,above:9pt,below:7pt,w:"bold")}
  authors(en:true)
  if p(s("abstract-en")){field([Abstract: ],s("abstract-en"),en:true)}
  if meta.keywords_en_list.len()>0{field([Keywords: ],meta.keywords_en_list.join("; "),en:true)}
 }
 v(7pt)
 {
  let targets=slots.bib_entries.map(e=>e.target).filter(p).map(label)
  let linked-ref(x)=if x.func()==link{x.dest in targets}else if x.has("children"){x.children.any(linked-ref)}else if x.has("body"){linked-ref(x.body)}else{false}
  let ref-raised(x)=box(height:0pt,baseline:0pt,move(dy:-11.5pt,text(font:latin-serif,size:12pt,top-edge:"cap-height",bottom-edge:0pt,x.body)))
  show super:x=>if linked-ref(x.body){ref-raised(x)}else{x}
  show link:x=>if x.dest in targets{
   show super:ref-raised
   x
  }else{x}
  s("body")
 }
 if p(s("appendix")){block(sticky:true,above:7pt,below:5pt,face([附录],12pt));s("appendix")}
 if not meta.is_blind and p(s("acknowledgements")){s("acknowledgements")}
 if slots.at("bibliography",default:none) not in (none,[]){
  block(sticky:true,above:9pt,below:5pt,face([参 考 文 献],10.5pt))
  set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:4.3pt,spacing:4.3pt,justify:false)
  {set par(hanging-indent:17pt);slots.at("bib_manual", default: none)}
  for e in slots.bib_entries{
   let tr=if e.lang=="zh" and e.key!=""{translations.at(e.key,default:none)}
   block(width:100%,below:4.3pt,{
    if e.target!=none{[#metadata(none)#label(e.target)]}
    pad(left:17pt,par({
     h(-17pt)
     if e.label!=none{e.label;h(.4em)}
     e.body
     if p(tr){linebreak();face(tr,9pt,font:latin-serif)}
    }))
   })
  }
 }
}
