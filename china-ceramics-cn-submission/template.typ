#import "/__oni__/bib.typ": oni-bib-default
#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let a=if meta.is_blind{()}else{meta.authors}
 let f(k)=meta.at(k,default:none)
 let s(k)=slots.at(k,default:[])
 let p(v)=v!=none and v!="" and v!=[]
 let latin=latin-serif.slice(0,5)
 let serif=(..latin,..zh-serif)
 let sans=(..latin,..zh-sans)
 let z=10pt
 let g=21.2pt
 let t(x,zz,ff:serif,w:"regular")=text(x,font:ff,size:zz,top-edge:zz,bottom-edge:0pt,weight:w)
 let lineblock(x,zz,ff:serif,w:"regular",a:0pt,b:0pt,gap:7.1pt,is-center:false,sticky:false)=block(width:100%,above:a,below:b,sticky:sticky,{
  set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:not is-center)
  if is-center{align(center,t(x,zz,ff:ff,w:w))}else{t(x,zz,ff:ff,w:w)}
 })
 let get-map(k)={
  let o=(:)
  if p(f(k)){for line in f(k).split("\n"){let q=line.split("=");if q.len()>1 and p(q.first()){o.insert(q.first(),q.slice(1).join("="))}}}
  o
 }
 let cap-en=get-map("captions_en")
 let ref-en=get-map("references_en")
 let affiliations(x)=x.affiliation_list.map(y=>y.name).filter(p).dedup()
 let units=a.map(affiliations).flatten().dedup()
 let raw=a.map(x=>x.affiliation_list).flatten()
 let matching(u)={
  let x=raw.find(x=>x.name==u and p(x.at("name_en",default:none)))
  if x!=none{x.name_en}
 }
 let n(u)=str(units.position(x=>x==u)+1)
 let byline(en:false)={
  let authors=if en{a.filter(x=>p(x.at("name_en",default:none)))}else{a}
  let used=authors.map(affiliations).flatten().dedup()
  let uu=if en{units.filter(u=>u in used and p(matching(u)))}else{units}
  if authors.len()>0{
   let names=authors.map(x=>{
    let marks=affiliations(x).filter(u=>u in uu).map(n)
    [#if en{x.name_en}else{x.name}#if marks.len()>0{super(marks.join(","))}]
   }).join(if en{", "}else{"，"})
   lineblock(names,if en{8.5pt}else{13pt},ff:if en{latin}else{zh-kai},is-center:true,a:if en{5.4pt}else{16.5pt},b:if en{7.1pt}else{12.4pt},sticky:true)
   if uu.len()>0{
    let add=uu.map(u=>[#n(u).#h(.18em)#if en{matching(u)}else{u}]).join(if en{[; ]}else{[；]})
    lineblock([（#add）],8.5pt,ff:if en{latin}else{serif},is-center:true,b:if en{6pt}else{22.7pt},sticky:true)
   }
  }
 }
 set document(title:meta.title,author:a.map(x=>x.name))
 set page(paper:"a4",margin:(left:48.2pt,right:45.35pt,top:65.2pt,bottom:62.35pt),header:none,footer:none,numbering:none)
 set text(font:serif,lang:"zh",size:z,top-edge:z,bottom-edge:0pt)
 set par(first-line-indent:(amount:21pt,all:true),leading:g,spacing:g,justify:true)
 let hc=(counter("cc-h1"),counter("cc-h2"),counter("cc-h3"),counter("cc-h4"))
 show heading:x=>{
  let i=calc.min(x.level,4)-1
  context{
   let intro=i==0 and x.body==[引言] and hc.first().get().first()==0
   if not intro{hc.at(i).step()}
   for c in hc.slice(i+1){c.update(0)}
   context{
    let idx=if intro{"0"}else{hc.slice(0,i+1).map(h=>str(h.get().first())).join(".")}
    lineblock([#idx#h(.6em)#x.body],if i==0{13pt}else{10pt},ff:if i < 2{zh-sans}else{serif},w:if i < 2{"bold"}else{"regular"},a:if i==0{4.8pt}else{5.5pt},b:if i==0{13.4pt}else{15.7pt},sticky:true)
   }
  }
 }
 set math.equation(numbering:"(1)",number-align:end+horizon)
 set footnote(numbering:"1")
 set footnote.entry(separator:line(length:28%,stroke:.4pt),clearance:6pt,gap:7.1pt)
 show footnote.entry:set text(font:serif,size:8pt,top-edge:8pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:7.1pt,spacing:7.1pt)
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table): f=>context {
    if f.placement==none and measure(f.body,width:300pt).height>210pt{
      block(width:100%,breakable:true,{
        if f.caption!=none{block(sticky:true,above:0pt,below:f.gap,f.caption)}
        {show block:set block(breakable:true); f.body}
      })
    }else{f}
  }
 show figure.caption:x=>context{
  let tab=x.kind==table
  let idx=str(x.counter.get().first())
  let tag=(if tab{"表"}else{"图"})+idx
  lineblock({
   t([#tag#h(.7em)#x.body],8.5pt,ff:if tab{sans}else{serif},w:if tab{"bold"}else{"regular"})
   if p(cap-en.at(tag,default:none)){linebreak();t([#if tab{[Tab.]}else{[Fig.]}#idx#h(.55em)#(cap-en.at(tag))],8.5pt,ff:latin,w:if tab{"bold"}else{"regular"})}
  },8.5pt,is-center:true,a:7.2pt,b:5.5pt,gap:5.5pt,sticky:tab)
 }
 set table(stroke:none,align:center,inset:(x:3pt,y:2.1pt))
 show table.cell:set text(font:serif,size:8.5pt,top-edge:8.5pt,bottom-edge:0pt)
 show table.cell:set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt)
 show table:x=>{
  let hd=x.children.at(0,default:none)
  if hd!=none and hd.func()==table.header and not x.children.any(v=>v.func() in (table.hline,table.vline)){
   table(columns:x.columns,align:x.align,inset:x.inset,table.header(table.hline(stroke:1pt),..hd.children,table.hline(stroke:.5pt)),..x.children.slice(1),table.hline(stroke:1pt))
  }else{x}
 }
 let field(label,v,en:false)=if p(v){
  block(width:100%,pad(x:21pt,lineblock([#t(label,8.5pt,ff:if en{latin}else{sans},w:"bold")#v],8.5pt,ff:if en{latin}else{serif},gap:7.1pt)))
 }
 v(8.5pt)
 lineblock(meta.title,16pt,ff:zh-sans,w:"bold",is-center:true,sticky:true)
 byline()
 if a.len()==0 {v(12pt)}
 field([摘  要：],s("abstract"))
 if meta.keywords_list.len()>0 {field([关键词：],meta.keywords_list.join("；"))}
 let fields=((([中图法分类号：]),f("clc")),(([文献标识码：]),f("doc_mark")),(([文章编号：]),if not meta.is_blind{f("article_number")})).filter(q=>p(q.last()))
 if fields.len()>0{
  field([],fields.map(q=>[#t(q.first(),8.5pt,ff:sans,w:"bold")#q.last()]).join(h(2em)))
 }
 if p(f("title_en")){lineblock(f("title_en"),16pt,ff:zh-sans,w:"bold",is-center:true,a:13.5pt,b:if a.len()==0{6.5pt}else{0pt},gap:15.2pt,sticky:true)}
 byline(en:true)
 field([Abstract: ],s("abstract-en"),en:true)
 if meta.keywords_en_list.len()>0{field([Key words: ],meta.keywords_en_list.join("；"),en:true)}
 if not meta.is_blind{
  let d=((([收稿日期：]),f("received")),(([基金项目：]),f("funding")),(([作者简介：]),f("first_author")),(([E-mail: ]),f("first_email")),(([通信作者：]),f("correspondence")),(([E-mail: ]),f("correspondence_email")))
  let ns=d.filter(q=>p(q.last())).map(q=>[#q.first()#q.last()])
  if ns.len()>0{footnote(numbering:_=>[],ns.join(linebreak()));counter(footnote).update(0)}
 }
 v(12.9pt)
 s("body")
 if not meta.is_blind and p(s("acknowledgements")){s("acknowledgements")}
 if p(s("appendix")){lineblock([附录],10pt,ff:sans,w:"bold",a:10pt,sticky:true);s("appendix")}
 if (slots.at("bibliography",default:none) not in (none,[],[ ])){
  lineblock([参考文献],8.5pt,ff:sans,w:"bold",a:9.5pt,b:7.1pt,sticky:true)
  set text(font:serif,size:8.5pt,top-edge:8.5pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:7.1pt,spacing:7.1pt,justify:false)
  render-bib(slots.at("bib_manual", default: none))
  for e in slots.bib_entries{
   let eng=if e.lang=="zh"{ref-en.at(e.key,default:none)}
   block(width:100%,above:0pt,below:7.1pt,{
    if e.target!=none{[#metadata(none)#label(e.target)]}
    pad(left:16pt,par({h(-16pt);if e.label!=none{e.label;h(.45em)};e.body;if p(eng){linebreak();t(eng,8.5pt,ff:latin)}}))
   })
  }
 }
}
