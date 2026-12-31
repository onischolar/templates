#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("genai-disclosure": slots.at("genai-disclosure-blind", default: none))} else {slots}
  let slots = if meta.is_blind {
    let review-slots = slots
    for (original, anonymous) in (("data-availability", "anonymous-data-availability"), ("author-contributions", "anonymous-author-contributions"), ("conflicts", "anonymous-conflicts"), ("funding", "anonymous-funding"), ("ethics", "anonymous-ethics")) {
      let _ = review-slots.remove(original, default: none)
      if anonymous in slots { review-slots.insert(original, slots.at(anonymous)) }
    }
    review-slots
  } else { slots }
 show: oni-academic-defaults
 let blind=meta.at("is_blind",default:false)
 let authors=if blind {()}else{meta.at("authors",default:())}
 let s(k)=slots.at(k,default:[])
 let pitch=13.8pt
 set document(title:meta.title,author:authors.map(a=>a.name))
 set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
 set page(paper:"a4",margin:25mm,header-ascent:6pt,header:context{let n=counter(page).get().first();if n>1{align(right,str(n))}},footer:none)
 set par(leading:1.8pt,spacing:1.8pt,first-line-indent:(amount:14.2pt,all:false),justify:true)
 block(sticky:true,above:0pt,below:8pt,align(left,text(size:18pt,weight:"regular",meta.title)))
 for a in authors {
   let units=a.at("affiliation_list",default:()).map(u=>{let en=u.at("name_en",default:"");if en!="" and en!=none {en}else{u.at("name",default:"")}}).filter(u=>u!="").dedup()
   let country=a.at("country",default:"")
   let mail=a.at("email",default:"")
   block(sticky:true,above:0pt,below:pitch,align(left,{
     set par(first-line-indent:0pt,justify:false)
     a.name
     if units.len()>0 or (country!=none and country!="") or (mail!=none and mail!="") {
       linebreak()
       units.join("; ")
       if country!=none and country!="" {if units.len()>0 {[, ]};country}
       if mail!=none and mail!="" {if units.len()>0 or (country!=none and country!=""){[ ]};[(#mail)]}
     }
   }))
 }
 let hlabel(t)=block(sticky:true,above:pitch,below:1.8pt,align(left,text(weight:"bold",t)))
 let conflicts()={
   if s("conflicts") not in (none,[],[ ]) {hlabel([Competing interests]);s("conflicts")}
   else if meta.at("conflict_status",default:"unspecified")=="none" {hlabel([Competing interests]);[The author(s) declare none.]}
 }
 if meta.at("document_part",default:"manuscript")=="title-page" {
   if not blind {conflicts()}
   return
 }
 if not blind {conflicts()}

 if s("abstract")!=[] {hlabel([Abstract]);s("abstract")}
 let keywords=meta.at("keywords_list",default:())
 if keywords.len()>0 {block(above:pitch,below:pitch,align(left,[#strong[Keywords:] #keywords.join("; ")]))}
 set heading(numbering:(..ns)=>{let nums=ns.pos();nums.map(str).join(".")+(if nums.len()==1{"."}else{""})})
 show heading: it=>block(sticky:true,above:pitch,below:if it.level==1{pitch}else{1.8pt},align(left,text(weight:if it.level<=2{"bold"}else{"regular"},style:if it.level>=2{"italic"}else{"normal"},size:12pt,context{if it.numbering!=none{counter(heading).display(it.numbering);h(.4em)};it.body})))
 show heading.where(level:4):set heading(numbering:none)
 show quote.where(block:true):it=>block(above:pitch,below:pitch,inset:(x:1cm),{set par(first-line-indent:0pt);it.body;if it.attribution!=none{linebreak();it.attribution}})
 set figure.caption(separator:[. ])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.caption:it=>align(left,{set par(first-line-indent:0pt,justify:false);strong([#it.supplement #context it.counter.display(it.numbering).]);[ ];it.body})
 show figure.where(kind:image):it=>context{let gap=pitch;if it.placement==none{block(above:gap,below:gap,it)}else{set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}}
 show figure.where(kind:table):set block(breakable:true)
 set table(stroke:(_,y)=>(top:if y==0 {1.5pt},bottom:if y==0 {.5pt}),inset:(x:4pt,y:2pt),align:left+top)
 show table:set par(first-line-indent:0pt,justify:false)
 let ruled-table(it)={
   let head=it.children.at(0,default:none)
   if head!=none and head.func()==table.header and not it.children.any(v=>v.func()==table.hline or v.func()==table.footer){
     align(center,table(columns:it.columns,align:left+top,stroke:none,inset:(x:4pt,y:2pt),table.header(table.hline(stroke:1.5pt),..head.children,table.hline(stroke:.5pt)),..it.children.slice(1),table.footer(table.hline(stroke:1.5pt))))
   }else{it}
 }
 show table:t=>{
   if t.children.any(x=>x.func()==table.hline or x.func()==table.vline or x.func()==table.footer or (x.func()==table.header and x.children.any(y=>y.func()==table.hline or y.func()==table.vline))) {t}else{align(center,block(breakable:true,stroke:(bottom:1.5pt),t))}
 }
 show figure.where(kind:table): f => {
   let parts=oni-parts(f)
   if parts==none or parts.body.func()!=table {return f}
   let whole=block({
     set par(first-line-indent:0pt,hanging-indent:0pt)
     if parts.above and parts.caption!=none {parts.captions;v(figure.gap,weak:true)}
     align(center,ruled-table(parts.body))
     if not parts.above and parts.caption!=none {v(figure.gap,weak:true);parts.captions}
     if parts.note!=none {block(above:.35em,align(left,text(size:.85em,parts.note)))}
     parts.footnotes
   })
   if f.placement==none {whole}else{place(f.placement,scope:f.scope,float:true,whole)}
 }
 {set par(spacing:15.6pt);slots.body}
 let statements=(("data-availability",[Data availability statement]),("acknowledgements",[Acknowledgements]),("author-contributions",[Authorship contribution statement]),("funding",[Funding disclosure statement]),("conflicts",[Competing interests statement]),("ethics",[Ethical statement]),("genai-disclosure",[GenAI use disclosure statement]))
 if statements.any(pair=>s(pair.first())!=[] and (not blind or pair.first()!="acknowledgements") and (blind or pair.first()!="conflicts")) {
   hlabel([Reporting requirements])
   for (k,t) in statements {if s(k)!=[] and (not blind or k!="acknowledgements") and (blind or k!="conflicts"){hlabel(t);s(k)}}
 }
 if (slots.at("bibliography", default: none) not in (none, [], [ ])) {hlabel([References]);render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:1.8pt,hanging-indent:14.2pt)}
 if s("appendix")!=[] {hlabel([Appendices]);s("appendix")}
 if not blind and s("author-bio")!=[]{hlabel([About the author(s)]);s("author-bio")}
}
