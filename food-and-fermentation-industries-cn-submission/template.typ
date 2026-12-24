#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let a=if meta.is_blind{()}else{meta.authors}
 let p(x)=x!=none and x!="" and x!=[]
 let f(k)=meta.at(k,default:none)
 let s(k)=slots.at(k,default:[])
 let l=latin-serif.slice(0,5)
 let song=(..l,..zh-serif)
 let black=(..l,..zh-sans)
 let fang=(..l,..zh-fangsong)
 let kai=(..l,..zh-kai)
 let research=f("kind")!="review"
 let tf(v,z,ft:song,w:"regular")=text(v,font:ft,size:z,weight:w,top-edge:z,bottom-edge:0pt)
 let part(v,z,ft:song,w:"regular",g:5.1pt,above:0pt,below:0pt,ind:0pt,ctr:false,stick:false)=block(width:100%,above:above,below:below,sticky:stick,{
  set par(first-line-indent:(amount:ind,all:true),justify:not ctr,leading:g,spacing:g)
  if ctr{set text(overhang:false);align(center,tf(v,z,ft:ft,w:w))}else{tf(v,z,ft:ft,w:w)}
 })
 let mapped(k)={
  let d=(:)
  if p(f(k)){for ln in f(k).split("\n"){let q=ln.split("=");if q.len()>1 and p(q.first()){d.insert(q.first(),q.slice(1).join("="))}}}
  d
 }
 let cap=mapped("captions_en")
 let bio=mapped("author_profiles")
 let refs=mapped("reference_en")
 let corr=if p(f("corresponding")){f("corresponding").split("\n")}else{()}
 let en(x)=x.at("name_en",default:none)
 let az(x)=x.affiliation_list.map(r=>r.name).filter(p).dedup()
 let raw=a.map(x=>x.affiliation_list).flatten()
 let units=raw.map(x=>x.name).filter(p).dedup()
 let idx(v)=str(units.position(x=>x==v)+1)
 let tr(v)={
  let r=raw.find(q=>q.name==v and p(q.at("name_en",default:none)))
  if r!=none{r.name_en}
 }
 let byline(enmode:false)={
  let who=if enmode{a.filter(x=>p(en(x)))}else{a}
  let rel=who.map(az).flatten().dedup()
  let use=if enmode{units.filter(x=>x in rel and p(tr(x)))}else{units}
  if who.len()>0{
   let names=who.map(x=>{
    let n=if units.len()>1{az(x).filter(r=>r in use).map(idx).join(",")}else{""}
    [#(if enmode{en(x)}else{x.name})#if p(n){super(n)}]
   }).join(if enmode{", "}else{"，"})
   part(names,10.5pt,ft:if enmode{l}else{song},ctr:true,above:3pt,below:4.5pt,stick:true)
   if use.len()>0{
    let org=use.map(r=>{if units.len()>1{idx(r)+". "};if enmode{tr(r)}else{r}}).join(if enmode{[; ]}else{[；]})
    part([(#org)],9pt,ft:if enmode{l}else{song},ctr:true,below:5pt,stick:true)
   }
  }
 }
 let intro(x)=x.level==1 and x.body in ([引言],[前言],[Introduction])
 set document(title:meta.title,author:a.map(x=>x.name))
 set page(paper:"a4",background:image(if research{"official-watermark-study.svg"}else{"official-watermark-review.svg"},width:210mm,height:297mm),margin:(x:20mm,top:29.35mm,bottom:if research{35mm}else{20mm}),header-ascent:0pt,footer-descent:if research{8mm}else{0pt},header:{
  place(top+center,dy:47.5pt,tf([食品与发酵工业],10.5pt,ft:kai))
  place(top+center,dy:61.2pt,text([Food and Fermentation Industries],font:l,size:10.5pt,weight:"bold",style:"italic",top-edge:10.5pt,bottom-edge:0pt))
  place(top+center,dy:74.3pt,line(length:100%,stroke:.75pt))
 },footer:if research{context place(top+center,dy:-7.1pt,tf(str(counter(page).get().first()),9pt,ft:l))}else{none})
 set text(font:song,lang:"zh",size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
 set par(first-line-indent:(amount:21pt,all:true),leading:5.1pt,spacing:5.1pt,justify:true)
 let hcs=(counter("ffi1"),counter("ffi2"),counter("ffi3"),counter("ffi4"))
 show heading:x=>context{
  let i=calc.min(x.level,4)-1
  if not (intro(x) and hcs.first().get().first()==0){
   hcs.at(i).step()
   for c in hcs.slice(i+1){c.update(0)}
   context{
    let n=hcs.slice(0,i+1).map(c=>str(c.get().first())).join(".")
    part([#n#h(1em)#x.body],if i==0{12pt}else{10.5pt},ft:(fang,black,kai,song).at(i),w:if i==1{"bold"}else{"regular"},g:if i==0{3.6pt}else{12.9pt},above:if i==0{7.8pt}else{0pt},below:if i==0{7.8pt}else{0pt},stick:true)
   }
  }
 }
 set math.equation(numbering:"（1）",number-align:end+horizon)
 show math.equation.where(block:true):set text(size:9pt)
 set footnote(numbering:"①")
 set footnote.entry(separator:line(length:25%,stroke:.45pt),clearance:5pt,gap:4pt)
 show footnote.entry:set text(font:song,size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:image):set block(above:7.8pt,below:5.1pt)
 show figure.where(kind:table):set block(below:7.8pt)
 show figure.caption:q=>context{
  let tab=q.kind==table
  let n=q.counter.get().first()
  let en=cap.at((if tab{"表"}else{"图"})+str(n),default:none)
  let w=if tab{"bold"}else{"regular"}
  part({
   tf([#q.supplement#n#h(1em)#q.body],9pt,w:w)
   if p(en){linebreak();tf([#if tab{[Table ]}else{[Fig.]}#n#h(1em)#en],9pt,ft:l,w:w)}
  },9pt,g:4.5pt,ctr:true,stick:tab)
 }
 set table(stroke:none,inset:(x:3pt,y:2.25pt))
 show table.cell:set text(font:song,size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
 show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
 let han(v)=repr(v).contains(regex("\\p{script=Han}"))
 show table:q=>{
  let hd=q.children.at(0,default:none)
  if hd!=none and hd.func()==table.header and not q.children.any(v=>v.func() in (table.hline,table.vline)){
   let colnum=if q.columns==auto{1}else if repr(q.columns).starts-with("("){q.columns.len()}else{q.columns}
   let cells=(..hd.children,..q.children.slice(1))
   let langs=range(colnum).map(i=>cells.enumerate().any(((j,c))=>calc.rem(j,colnum)==i and han(c)))
   table(columns:q.columns,align:(x,y)=>if langs.at(x){left}else{center},inset:q.inset,table.header(table.hline(stroke:.75pt),..hd.children,table.hline(stroke:.4pt)),..q.children.slice(1),table.hline(stroke:.75pt))
  }else{q}
 }
 let metadata-foot()={
  let lines=()
  let b=a.filter(x=>p(bio.at(x.name,default:none)))
  if b.len()>0{lines.push([第一作者：#b.map(x=>[#x.name#h(.2em)#(bio.at(x.name))#if x.name in corr{[，通信作者]}]).join(linebreak())])}
  if p(f("funding")){lines.push([基金项目：#(f("funding"))])}
  let dates=((([收稿日期：]),f("received")),(([改回日期：]),f("revised"))).filter(q=>p(q.last()))
  if dates.len()>0{lines.push(dates.map(q=>[#q.first()#q.last()]).join([，]))}
  if lines.len()>0{footnote(numbering:_=>[],part(lines.join(linebreak()),7.5pt,g:4.5pt));counter(footnote).update(0)}
 }
 let abstract(label,val,enmode:false)=if p(val){
  pad(x:18pt,part([#tf(label,9pt,ft:if enmode{l}else{black},w:"bold")#h(.45em)#val],9pt,ft:if enmode{l}else{fang},g:4.5pt,above:6.75pt,below:6.75pt,ind:18pt))
 }
 part(meta.title,16pt,w:"bold",g:8pt,ctr:true,below:8pt,stick:true)
 byline()
 abstract([摘 要],s("abstract"))
 if meta.keywords_list.len()>0{abstract([关键词],meta.keywords_list.join("；"))}
 if p(f("title_en")){part(f("title_en"),16pt,ft:l,w:"bold",g:8pt,ctr:true,above:8pt,below:6pt,stick:true)}
 byline(enmode:true)
 abstract([ABSTRACT],s("abstract-en"),enmode:true)
 if meta.keywords_en_list.len()>0{abstract([Key words],meta.keywords_en_list.join("; "),enmode:true)}
 if not meta.is_blind{metadata-foot()}
 s("body")
 if not meta.is_blind and p(s("acknowledgements")){part([致谢],10.5pt,ft:black,above:7.8pt,below:5.1pt,stick:true);s("acknowledgements")}
 if p(s("appendix")){part([附录],10.5pt,ft:black,above:7.8pt,below:5.1pt,stick:true);s("appendix")}
 if slots.bibliography not in (none,[],[ ]){
  part([参 考 文 献],10.5pt,ft:black,w:"bold",ctr:true,above:7.8pt,below:5.1pt,stick:true)
  set text(size:9pt,font:song,top-edge:9pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  {slots.at("bib_manual", default: none)}
  for e in slots.bib_entries{
   if e.target!=none{[#metadata(none)#label(e.target)]}
   let en=if e.lang=="zh"{refs.at(e.key,default:none)}
   pad(left:18pt,par({h(-18pt);if e.label!=none{e.label;h(.35em)};e.body;if p(en){linebreak();tf(en,9pt,ft:l)}}))
  }
 }
}
