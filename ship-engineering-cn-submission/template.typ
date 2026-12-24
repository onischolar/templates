#import "/__oni__/bib.typ": render-bib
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
 let p(v)=v!=none and v!="" and v!=[]
 let f(k)=meta.at(k,default:none)
 let s(k)=slots.at(k,default:[])
 let l=latin-serif.slice(0,5)
 let song=(..l,..zh-serif)
 let hei=(..l,..zh-sans)
 let fsong=(..l,..zh-fangsong)
 let kai=(..l,..zh-kai)
 let tf(v,n,ft:song,w:"regular")=text(v,size:n,font:ft,weight:w,top-edge:n,bottom-edge:0pt)
 let fixed(v,n,ft:song,w:"regular",a:0pt,b:0pt,g:4pt,ctr:false,sticky:false)=block(width:100%,above:a,below:b,sticky:sticky,{
  set par(first-line-indent:0pt,justify:not ctr,leading:g,spacing:g)
  if ctr{align(center,tf(v,n,ft:ft,w:w))}else{tf(v,n,ft:ft,w:w)}
 })
 let lines(k)={
  let o=(:)
  if p(f(k)){for line in f(k).split("\n"){let q=line.split("=");if q.len()>1 and p(q.first()){o.insert(q.first(),q.slice(1).join("="))}}}
  o
 }
 let captions=lines("captions_en")
 let translations=lines("references_en")
 let an(x)=x.affiliation_list.map(v=>v.name).filter(p).dedup()
 let raw=a.map(x=>x.affiliation_list).flatten()
 let units=raw.map(x=>x.name).filter(p).dedup()
 let id(u)=str(units.position(x=>x==u)+1)
 let tr(u)={
  let x=raw.find(x=>x.name==u and p(x.at("name_en",default:none)))
  if x!=none{x.name_en}
 }
 let en(x)=x.at("name_en",default:none)
 let corr=if p(f("corresponding")){f("corresponding").split("\n")}else{()}
 let byline(enmode:false)={
  let shown=if enmode{a.filter(v=>p(en(v)))}else{a}
  let used=shown.map(an).flatten().dedup()
  let u=if enmode{units.filter(v=>v in used and p(tr(v)))}else{units}
  if shown.len()>0{
   let seq=shown.map(x=>{
    let tags=an(x).filter(v=>v in u).map(id).join(",")+(if x.name in corr{"*"}else{""})
    let nm=if enmode{en(x)}else if x.name.contains(regex("^\\p{script=Han}{2}$")){x.name.clusters().join("  ")}else{x.name}
    [#nm#if p(tags){super(tags)}]
   }).join(if enmode{", "}else{"，"})
   fixed(seq,if enmode{12pt}else{14pt},ft:if enmode{l}else{zh-kai},a:if enmode{21.1pt}else{39.9pt},b:if enmode{2pt}else{9.4pt},ctr:true,sticky:true)
   if u.len()>0{
    let row=u.map(v=>[#id(v). #if enmode{tr(v)}else{v}]).join(if enmode{[; ]}else{[；]})
    pad(x:20pt,fixed([（#row）],9pt,ft:if enmode{l}else{song},g:if enmode{1.3pt}else{7.6pt},b:if enmode{13.4pt}else{14.1pt},sticky:true))
   }
  }
 }
 set document(title:meta.title,author:a.map(x=>x.name))
 set page(paper:"a4",margin:(left:68.05pt,right:56.7pt,top:79.4pt,bottom:76.55pt),header:none,footer-descent:0pt,footer:context place(top+center,dy:6.05pt,tf(counter(page).display("1"),9pt,ft:l)),numbering:none)
 set text(font:song,lang:"zh",size:10pt,top-edge:10pt,bottom-edge:0pt)
 set par(first-line-indent:(amount:20pt,all:true),leading:4pt,spacing:4pt,justify:true)
 let hc=(counter("ship-h1"),counter("ship-h2"),counter("ship-h3"),counter("ship-h4"))
 show heading:x=>context{
  let k=calc.min(x.level,4)-1
  let intro=k==0 and x.body==[引言] and hc.first().get().first()==0
  if not intro{hc.at(k).step()}
  for h in hc.slice(k+1){h.update(0)}
  context{
   let no=if intro{"0"}else{hc.slice(0,k+1).map(c=>str(c.get().first())).join(".")}
   fixed([#no#h(.85em)#x.body],if k==0{10.5pt}else{10pt},ft:if k < 2{hei}else{kai},w:if k < 2{"bold"}else{"regular"},a:8pt,b:5pt,sticky:true)
  }
 }
 set math.equation(numbering:"（1）",number-align:end+horizon)
 set footnote(numbering:"①")
 set footnote.entry(separator:line(length:29%,stroke:.4pt),clearance:5pt,gap:4pt)
 show footnote.entry:set text(font:song,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.caption:x=>context{
  let tab=x.kind==table
  let no=x.counter.get().first()
  let en=captions.at((if tab{"表"}else{"图"})+str(no),default:none)
  fixed({
   [#x.supplement#no#h(.7em)#x.body]
   if p(en){linebreak();tf([#if tab{[Tab.]}else{[Fig.]} #no#h(.6em)#en],9pt,ft:l)}
  },9pt,ctr:true,g:3.2pt,a:5pt,b:5pt,sticky:tab)
 }
 set table(stroke:none,align:center,inset:(x:3pt,y:2.75pt))
 show table.cell:set text(font:song,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show table.cell:set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt)
 show table:t=>{
  let h=t.children.at(0,default:none)
  if h!=none and h.func()==table.header and not t.children.any(x=>x.func() in (table.hline,table.vline)){
   table(columns:t.columns,align:t.align,inset:t.inset,table.header(table.hline(stroke:.8pt),..h.children,table.hline(stroke:.45pt)),..t.children.slice(1),table.hline(stroke:.8pt))
  }else{t}
 }
 let abstract(enmode:false)={
  let v=if enmode{s("abstract-en")}else{s("abstract")}
  if p(v){v}else{
   let keys=if enmode{(("purpose_en","Purpose"),("method_en","Method"),("results_en","Results"),("conclusion_en","Conclusion"))}else{(("purpose","目的"),("method","方法"),("results","结果"),("conclusion","结论"))}
   keys.filter(x=>p(f(x.first()))).map(x=>[#strong(text("["+x.last()+"]"))#h(.3em)#(f(x.first()))]).join(if enmode{[ ]}else{[]})
  }
 }
 let detail(title,v,enmode:false,a:0pt,b:6pt)=if p(v){
  pad(left:if enmode{20pt}else{40pt},right:20pt,
   fixed([#tf(title,10pt,ft:if enmode{l}else{hei},w:"bold")#v],10pt,ft:if enmode{l}else{fsong},g:if enmode{4pt}else{5pt},a:a,b:b))
 }
 v(40.4pt)
 fixed(meta.title,22pt,ft:zh-serif,w:"bold",ctr:true,sticky:true)
 byline()
 if a.len()==0{v(20pt)}
 detail([摘  要：],abstract(),a:10pt,b:12pt)
 if meta.keywords_list.len()>0{detail([关键词：],meta.keywords_list.join("；"),b:20pt)}
 let cc=((([中图分类号：]),f("clc")),(([文献标志码：]),f("doc_mark"))).filter(x=>p(x.last()))
 if cc.len()>0{detail([],cc.map(t=>[#tf(t.first(),10pt,ft:hei,w:"bold")#t.last()]).join(h(2em)),b:19pt)}
 if p(f("title_en")){fixed(f("title_en"),16pt,ft:l,w:"bold",ctr:true,a:10pt,sticky:true)}
 byline(enmode:true)
 detail([Abstract: ],abstract(enmode:true),enmode:true,a:7pt,b:10pt)
 if meta.keywords_en_list.len()>0{detail([Key words: ],meta.keywords_en_list.join("; "),enmode:true,b:10pt)}
 v(10pt)
 s("body")
 if not meta.is_blind and p(s("acknowledgements")){fixed([致谢],10.5pt,ft:hei,w:"bold",a:8pt,sticky:true);s("acknowledgements")}
 if p(s("appendix")){fixed([附录],10.5pt,ft:hei,w:"bold",a:8pt,sticky:true);s("appendix")}
 if (slots.at("bibliography",default:none) not in (none,[],[ ])){
  fixed([参考文献：],10pt,ft:hei,w:"bold",a:12pt,b:7pt,sticky:true)
  set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
  render-bib(slots.at("bib_manual", default: none))
  for e in slots.bib_entries{
   let x=if e.lang=="zh"{translations.at(e.key,default:none)}
   block(width:100%,above:0pt,below:5pt,{
    if e.target!=none{[#metadata(none)#label(e.target)]}
    pad(left:20pt,par({h(-20pt);if e.label!=none{tf(e.label,9pt);h(.2em)};tf(e.body,9pt);if p(x){linebreak();tf(x,9pt,ft:l)}}))
   })
  }
 }
 if not meta.is_blind{
  let ds=((f("received"),[收稿日期：]),(f("revised"),[修回日期：]),(f("accepted"),[录用日期：])).filter(x=>p(x.first()))
  if ds.len()>0{fixed(ds.map(x=>[#x.last()#x.first()]).join("；"),9pt,a:10pt,b:5pt)}
  for (title,val) in (([作者简介：],f("first_author")),([通信作者：],f("correspondence")),([基金项目：],f("funding"))){
   if p(val){fixed([#tf(title,9pt,ft:hei,w:"bold")#val],9pt,b:5pt)}
  }
 }
 let nov=f("self_review_novelty")
 let rem=f("self_review_remark")
 fixed([作者自评推荐表],14pt,ft:hei,w:"bold",a:18pt,b:6pt,ctr:true,sticky:true)
 fixed([（供审稿专家核实参考）],10pt,ft:hei,b:7pt,ctr:true,sticky:true)
 {
  set par(first-line-indent:0pt,justify:true,leading:4pt,spacing:4pt)
  table(columns:(65pt,1fr),stroke:.5pt,inset:(x:6pt,y:5pt),align:(center,left),rows:auto,
   block(height:50pt,align(horizon,tf([本文主要#linebreak()创新点：],12pt,ft:hei))),table.cell(align:left+top,if p(nov){tf(nov,10pt)}else{[]}),
   block(height:20pt,align(horizon,tf([备注：],12pt,ft:hei))),if p(rem){tf(rem,10pt)}else{[]})
 }
}
