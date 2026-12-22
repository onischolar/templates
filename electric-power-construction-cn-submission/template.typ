#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
 show figure.where(kind:image): it=>context {let step=text.size + par.leading; if it.placement==none {block(above:step,below:step,breakable:false,it)}
 else {set place(clearance:calc.max(step.to-absolute(),place.clearance.to-absolute()));it}}
 show:oni-academic-defaults
 let a=if meta.is_blind{()}else{meta.authors}
 let f(k)=meta.at(k,default:none)
 let s(k)=slots.at(k,default:[])
 let p(v)=v!=none and v!="" and v!=[]
 let z=10.5pt
 let g=5.1pt
 let font=(..latin-serif,..zh-serif)
 let gtext(t,s,f,weight:"regular")=text(font:f,size:s,top-edge:s,bottom-edge:0pt,weight:weight,t)
 let lab(t)=text(font:zh-sans,weight:"bold",t)
 let lline(t,s,ff,above:0pt,below:0pt,weight:"regular")=block(width:100%,sticky:true,above:above,below:below,{
  set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  align(center,gtext(t,s,ff,weight:weight))
 })
 let exact(a)=a.affiliation_list.map(x=>x.name).filter(p).dedup()
 let raw=a.map(x=>x.affiliation_list).flatten()
 let us=raw.map(x=>x.name).filter(p).dedup()
 let n(u)=str(us.position(x=>x==u)+1)
 let tr(u)={
  let q=raw.find(x=>x.name==u and p(x.at("name_en",default:none)))
  if q!=none{q.name_en}
 }
 let authors(en:false)={
  let xx=if en{a.filter(x=>p(x.at("name_en",default:none)))}else{a}
  let used=xx.map(exact).flatten().dedup()
  let shown=if en{us.filter(u=>u in used and p(tr(u)))}else{us}
  let face=if en{latin-serif}else{zh-sans}
  if xx.len()>0{
   let names=xx.map(x=>{
    let nums=exact(x).filter(u=>u in shown)
    let indices=nums.map(n)
    let mark=indices.join(",")
    [#if en{x.name_en}else{x.name}#if p(mark){super(mark)}]
   }).join(if en{", "}else{"，"})
   lline(names,10.5pt,face,above:4pt,below:7pt)
  }
  if shown.len()>0{
   let group=shown.map(u=>[#n(u). #if en{tr(u)}else{u}]).join(if en{[; ]}else{[；]})
   lline([( #group )],9pt,if en{latin-serif}else{font},below:9pt)
  }
 }
 let ecaps=(:)
 if p(f("captions_en")){
  for ln in f("captions_en").split("\n"){
   let q=ln.split("=")
   if q.len()>1 and p(q.first()){ecaps.insert(q.first(),q.slice(1).join("="))}
  }
 }
 set document(title:meta.title,author:a.map(x=>x.name))
 set page(paper:"a4",margin:(x:59.55pt,y:72pt),header:none,footer:none,numbering:none)
 set text(font:font,size:z,top-edge:z,bottom-edge:0pt,lang:"zh")
 set par(first-line-indent:(amount:21pt,all:true),leading:g,spacing:g,justify:true)
 let hs=(counter("epc-h1"),counter("epc-h2"),counter("epc-h3"),counter("epc-h4"))
 show heading:x=>{
  let i=calc.min(x.level,4)-1
  context{
   let intro=i==0 and hs.first().get().at(0,default:0)==0 and [引言]==x.body
   if not intro{hs.at(i).step()}
   for c in hs.slice(i+1){c.update(0)}
   context{
    let n=hs.slice(0,i+1).map(c=>str(c.get().at(0,default:0))).join(".")
    block(sticky:true,above:if i==0{8pt}else{6pt},below:6pt,{
     set par(first-line-indent:0pt,justify:false)
     gtext([#n#h(.8em)#x.body],if i==0{12pt}else{10.5pt},zh-sans,weight:if i < 2{"bold"}else{"regular"})
    })
   }
  }
 }
 set footnote(numbering:"①")
 set footnote.entry(separator:line(length:30%,stroke:.4pt),clearance:5pt,gap:4pt)
 show footnote.entry:set text(size:8pt,top-edge:8pt,bottom-edge:0pt)
 let app=state("epc-app","")
 set math.equation(numbering:"(1)")
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.caption:x=>context {
  let idx=x.counter.get().at(0,default:1)
  let tab=x.kind==table
  let vid=app.at(x.location())+str(idx)
  let k=(if tab{"表"}else{"图"})+vid
  let t=ecaps.at(k,default:none)
  block(width:100%,sticky:tab,above:5pt,below:5pt,{
   set par.line(numbering:none)
   set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
   align(center,{
    gtext([#k#h(.65em)#x.body],9pt,zh-sans,weight:"bold")
    if p(t){linebreak();gtext([#if tab{[Table]}else{[Fig.]}#h(.4em)#vid#h(.65em)#t],9pt,latin-serif)}
   })
  })
 }
 set table(stroke:none,align:center,inset:(x:3pt,y:2.5pt))
 show table.cell:set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
 show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
 show table:t=>{
  let hd=t.children.at(0,default:none)
  if hd!=none and hd.func()==table.header and not t.children.any(v=>v.func() in (table.hline,table.vline)){
   table(columns:t.columns,align:t.align,inset:t.inset,table.header(table.hline(stroke:.75pt),..hd.children,table.hline(stroke:.42pt)),..t.children.slice(1),table.hline(stroke:.75pt))
  }else{t}
 }
 let field(label,arg,size:10.5pt,en:false,spacing:g)=if p(arg){
  set text(font:if en{latin-serif}else{font},size:size,top-edge:size,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:spacing,spacing:spacing,justify:true)
  par([#if en{strong(label)}else{lab(label)}#arg])
 }
 let parts(en:false)={
  let labels=if en{([\[Objective\] ],[\[Methods\] ],[\[Results\] ],[\[Conclusions\] ])}else{([〖目的〗],[〖方法〗],[〖结果〗],[〖结论〗])}
  let keys=if en{("aim_en","method_en","result_en","conclusion_en")}else{("aim","method","result","conclusion")}
  let vals=keys.map(f)
  if vals.all(p){range(4).map(i=>labels.at(i)+text(vals.at(i))).join(if en{[ ]}else{[]})}
 }
 if not meta.is_blind{
  field([基金项目：],f("funding"),spacing:20.7pt)
  field([Funding: ],f("funding_en"),en:true,spacing:20.7pt)
 }
 v(4pt)
 lline(meta.title,16pt,zh-sans,below:12pt)
 authors()
 let az=parts()
 field([摘要：],if p(az){az}else{s("abstract")},spacing:20.7pt)
 if meta.keywords_list.len()>0{field([关键词：],meta.keywords_list.join("；"),spacing:20.7pt)}
 field([中图分类号：],f("clc"),spacing:20.7pt)
 if p(f("title_en")) or p(s("abstract-en")) or meta.keywords_en_list.len()>0{
  v(9pt)
  if p(f("title_en")){lline(f("title_en"),10.5pt,latin-serif,below:8pt,weight:"bold")}
  authors(en:true)
  let ae=parts(en:true)
  field([ABSTRACT: ],if p(ae){ae}else{s("abstract-en")},en:true)
  if meta.keywords_en_list.len()>0{field([KEYWORDS: ],meta.keywords_en_list.join("; "),en:true)}
 }
 v(7pt)
 let rr=(:)
 if p(f("translated_refs")){
  for ln in f("translated_refs").split("\n"){
   let v=ln.split("=")
   if v.len()>1 and p(v.first()){rr.insert(v.first(),v.slice(1).join("="))}
  }
 }
 columns(2,gutter:21.2pt,{
  s("body")
  if not meta.is_blind{
   field([致谢：],s("acknowledgements"))
   field([作者贡献：],f("contributions"))
  }
  if slots.bib_entries.len()>0{
   lline([参考文献],10.5pt,zh-sans,above:7pt,below:5pt,weight:"bold")
   {
    set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:4.8pt,spacing:4.8pt,justify:false)
    for e in slots.bib_entries{
     let tr=if e.lang=="zh" and e.key!=""{rr.at(e.key,default:none)}
     block(width:100%,below:4.8pt,{
      if e.target!=none{[#metadata(none)#label(e.target)]}
      pad(left:15pt,par({
       h(-15pt)
       if e.label!=none{e.label;h(.4em)}
       e.body
       if p(tr){linebreak();gtext(tr,9pt,latin-serif)}
      }))
     })
    }
   }
  }
  if not meta.is_blind{
   field([作者简介：],f("author_bios"),size:7.5pt,spacing:5pt)
   field([稿件联系人：],f("contact"),size:7.5pt,spacing:5pt)
  }
  if p(s("appendix")){
   let display-app(ix,anchor,ttl,body)={
    let letter=numbering("A",ix)
    app.update(letter)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set figure(numbering:n=>letter+str(n))
    set math.equation(numbering:n=>"("+letter+str(n)+")")
    show heading.where(depth:1):x=>lline([附录#letter#h(.7em)#x.body],12pt,zh-sans,above:7pt,below:6pt,weight:"bold")
    if p(ttl){anchor;ttl}else{lline([附录#letter],12pt,zh-sans,above:7pt,below:6pt,weight:"bold")}
    body
   }
   let seq=s("appendix")
   let atoms=if seq.has("children"){seq.children}else{(seq,)}
   let is-title(el)=el!=none and el.func()==heading and el.at("depth",default:1)==1
   let meaningful(el)={
    let kind=repr(el.func())
    if kind=="sequence"{el.children.any(meaningful)}
    else if kind=="text"{el.text.match(regex("\\S"))!=none}
    else{kind not in ("space","parbreak","context")}
   }
   let ix=1
   let chunk=()
   let title=none
   let anchor=[]
   let later=[]
   for (j,el) in atoms.enumerate(){
    if is-title(el){
     if chunk.any(meaningful) or p(title){
      display-app(ix,anchor,title,chunk.join())
      ix+=1
      anchor=later
     }else{anchor=chunk.join()+later}
     chunk=()
     later=[]
     title=el
    }else if is-title(atoms.at(j+1,default:none)) and repr(el.func())=="context"{
     later=el
    }else if el.func()!=parbreak or chunk.len()>0{
     chunk.push(el)
    }
   }
   if chunk.len()>0 or p(title){display-app(ix,anchor,title,chunk.join())}
  }
 })
}
