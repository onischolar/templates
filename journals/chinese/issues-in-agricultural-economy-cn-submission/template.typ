#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let a=if meta.is_blind{()}else{meta.authors}
 let f(k)=meta.at(k,default:none)
 let s(k)=slots.at(k,default:[])
 let p(v)=v!=none and v!="" and v!=[]
 let sz=10.5pt
 let gap=5.5pt
 let black(t)=text(font:zh-sans,weight:"bold",t)
 let pa(t)=block(width:100%,sticky:true,align(center,t))
 let face(t,z,font,weight:"regular")=text(font:font,size:z,weight:weight,top-edge:z,bottom-edge:0pt,t)
 let primary=(:)
 if p(f("main_units")){
  for ln in f("main_units").split("\n"){
   let q=ln.split("=")
   if q.len() > 1{primary.insert(q.first(),q.slice(1).join("="))}
  }
 }
 let units(x)={
  let uu=x.affiliation_list.filter(u=>p(u.name))
  let names=uu.map(u=>u.name).dedup()
  let chosen=primary.at(x.name,default:none)
  let wanted=if chosen in names{(chosen,)}else{names}
  wanted.map(n=>uu.find(u=>u.name==n))
 }
 let corr=if a.len() > 1{a.slice(1).find(x=>x.name==f("corresponding"))}
 let source-numbers=if p(f("data_note_numbers")){f("data_note_numbers").split(regex("[,，、;； \n]+"))}else{()}
 let nt=counter("iae-note-global")
 let rec(mark)={
  let others=query(selector(<iae-note>).before(mark.location()))
  let n=others.filter(x=>x.location()!=mark.location() and x.location().page()==mark.location().page() and x.value.last()==mark.value.last()).len()+1
  if mark.value.last(){numbering("①",n)}else{"*"*n}
 }
 set document(title:meta.title,author:a.map(q=>q.name))
 set page(columns:2,width:493pt,height:726pt,margin:(left:10.2pt,right:10.2pt,top:55pt,bottom:23pt),header:none,footer:none,numbering:none)
 set text(font:(..latin-serif,..zh-serif),size:sz,top-edge:sz,bottom-edge:0pt,lang:"zh")
 set par(first-line-indent:(amount:2em,all:true),leading:gap,spacing:gap,justify:true)
 let labels=("一、","（一）","1","（1）")
 set heading(numbering: (..n) => numbering(labels.at(calc.min(n.pos().len(),4)-1),n.pos().last()), supplement: [节])
 show heading:x=>{
  let j=calc.min(x.level,4)-1
  context {
   let n=if x.numbering==none {[]} else {numbering(x.numbering,..counter(heading).at(x.location()))}
   if j < 2{
    let h=face([#n#x.body],if j==0{12pt}else{10.5pt},if j==0{zh-kai}else{zh-sans},weight:if j==0{"regular"}else{"bold"})
    if j==0 and counter(heading).at(x.location()).first()==1 and query(footnote).len()==0{
     place(top+center,scope:"parent",float:true,clearance:5.5pt,block(width:100%,align(center,h)))
    }else{block(width:100%,sticky:true,above:6.5pt,below:5.5pt,{
     set par(first-line-indent:0pt,justify:false)
     if j==0{align(center,h)}else{pad(left:21pt,h)}
    })}
   }else{[#n#h(.65em)#x.body#h(.65em)]}
  }
 }
 set math.equation(numbering:"（1）")
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):f=>context{
  if f.scope=="parent" and f.placement!=none{
   let native-marks=(:)
   for m in query(<iae-note>){native-marks.insert(str(m.value.at(1)),rec(m))}
   set footnote(numbering:n=>native-marks.at(str(n),default:"*"))
   f
  }else{f}
 }
 set figure.caption(separator:[#h(.8em)])
 show figure.caption:set align(center)
 show figure.caption:set text(font:zh-sans,size:9pt,weight:"bold",top-edge:9pt,bottom-edge:0pt)
 show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
 show figure.caption.where(position:top):set block(sticky:true)
 set table(align:left,stroke:none,inset:(x:3pt,y:2.5pt))
 show table.cell:set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
 show table.cell:set par(first-line-indent:0pt,leading:4.4pt,spacing:4.4pt)
 show table.cell:c=>{
  let b=c.body
  if c.y > 0 and b.func()==text and b.text.match(regex("^[+-]?[0-9]+([.][0-9]+)?$"))!=none{
   let pair=b.text.split(".")
   grid(columns:(1fr,1fr),align:(right,left),text(pair.first()),if pair.len() > 1{text("."+pair.last())}else{[]})
  }else{c}
 }
 show table:t=>{
  let c=t.children.at(0,default:none)
  if c!=none and c.func()==table.header and not t.children.any(r=>r.func() in (table.hline,table.vline)){
   table(columns:t.columns,align:(x,y)=>if y==0{center}else{left},inset:t.inset,table.header(table.hline(stroke:.74pt),..c.children,table.hline(stroke:.43pt)),..t.children.slice(1),table.hline(stroke:.74pt))
  }else{t}
 }
 set footnote.entry(separator:line(length:34%,stroke:.36pt),clearance:5pt,gap:2.4pt,indent:0pt)
 show footnote.entry:e=>context {
  let original=e.note.location()
  let mark=query(<iae-note>).find(m=>m.value.first()==original)
  set par(first-line-indent:0pt,leading:3.8pt,spacing:3.8pt)
  let body=e.note.body
  let clean(t)={
   if t.func()==text{text(t.text.replace(regex("[.。．]$"),""))}
   else if t.has("children") and t.children.len() > 0{t.children.slice(0,-1).join()+clean(t.children.last())}
   else{t}
  }
  face([#face(if mark!=none{rec(mark)}else{"*"},6.5pt,zh-serif)#h(.65em)#if mark!=none{clean(body)}else{body}],7.5pt,zh-serif)
 }
 set columns(gutter:21pt)
 let front=()
 if p(f("funding")){front.push([项目来源：#f("funding")])}
 if corr!=none{front.push([#corr.name 为本文通讯作者])}
 let front-matter={
 v(39pt)
 pa([#face(meta.title,24pt,zh-kai)#if not meta.is_blind and front.len()>0{super("*")}])
 if p(f("subtitle")){v(7pt);pa(face(f("subtitle"),14pt,zh-fangsong))}
 if a.len()>0{
  v(16pt)
  for x in a{
   let uu=units(x)
   pa([#face(x.name,14pt,zh-kai)#if uu.len() > 0{h(.55em);face([（#uu.map(y=>y.name).join("；")）],10.5pt,zh-serif)}])
  }
 }
 v(12pt)
 {
  set text(font:zh-kai,lang:"zh")
  if p(s("abstract")){par([#black[摘　要：]#s("abstract")])}
  if meta.keywords_list.len()>0{par([#black[关键词：]#meta.keywords_list.join("；")])}
 }
 v(8pt)
 }
 let front-note()={
  if not meta.is_blind and front.len()>0{place(bottom,scope:"parent",float:true,clearance:5pt,block(width:100%,{
   set text(font:zh-serif,size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
   set par(first-line-indent:0pt,leading:3.8pt,spacing:3.8pt,justify:false)
   line(length:34%,stroke:.36pt);v(2.4pt)
   [#text("*",size:6.5pt)#h(.65em)#front.join([；])]
  }))}
 }
 context{
  if query(footnote).len()>0{
   set page(columns:1)
   front-matter
   front-note()
  }else{
   place(top,scope:"parent",float:true,clearance:0pt,front-matter)
   front-note()
  }
 }
 {
  {
   show footnote:q=>{
    nt.step()
    context {
     let data=str(nt.get().first()) in source-numbers
     [#metadata((q.location(),counter(footnote).at(q.location()).first(),data)) <iae-note>]
     context {
      let mark=query(<iae-note>).find(m=>m.value.first()==q.location())
      if mark!=none{[#text("\u{2060}")#super(rec(mark))]}
     }
    }
   }
   oni-run-in-headings(s("body"), levels: (3, 4, 5, 6))
   let render-appendix(doc, lab: "附录", formula-label: [式], flow: x => x, heading-style: none) = {
     counter(heading).update(0)
     set heading(supplement: lab, numbering: (..args) => {
       let ns = args.pos()
       if ns.len() == 1 { lab + " " + numbering("A", ns.first()) }
       else { numbering("A.1", ..ns) }
     })
     show heading.where(level: 1): h => if heading-style == none { h } else { context {
       let n = if h.numbering == none { [] } else { numbering(h.numbering, ..counter(heading).at(h.location())) }
       heading-style(if n == [] { h.body } else { [#n #h.body] })
     }}
     let nodes = doc.fields().at("children", default: (doc,))
     let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
     let part(content, letter) = {
       for kind in (image, table) { counter(figure.where(kind: kind)).update(0) }
       counter(math.equation).update(0)
       let num(n) = letter + str(n)
       show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: num)
       show math.equation.where(block: true): set math.equation(numbering: n => "(" + num(n) + ")", supplement: formula-label)
       flow(content)
     }
     if cuts.len() == 0 {
       heading(numbering: none)[#lab A]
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
   if p(s("appendix")){
     render-appendix(s("appendix"),heading-style:v=>block(sticky:true,above:8pt,black(v)),flow:x=>oni-run-in-headings(x,levels:(3, 4, 5, 6)))
   }
  }
  if not meta.is_blind and p(s("acknowledgements")){block(sticky:true,above:8pt,black[致谢]);s("acknowledgements")}
  if slots.bibliography not in (none,[]){
   block(sticky:true,above:8pt,below:4pt,face([参考文献],9pt,zh-sans,weight:"bold"))
   set text(size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
   {set par(first-line-indent:0pt);(slots.at("bib_manual", default: none))}
   let vv=slots.bib_entries
   let zh=vv.filter(y=>y.lang=="zh")
   oni-bib-default(mode:"hanging",entries:vv.filter(y=>y.lang!="zh")+zh,hanging-indent:15pt,leading:4pt,entry-spacing:4pt)
  }
 }
 let endmatter={
 if p(f("title_en")) or p(s("abstract-en")) or meta.keywords_en_list.len()>0{
  v(13pt)
  set text(font:latin-serif,lang:"en")
  if p(f("title_en")){pa(face(f("title_en"),16pt,latin-serif,weight:"bold"));v(6pt)}
  let en=a.filter(x=>p(x.at("name_en",default:none)))
  if en.len() > 0{pa(face(en.map(x=>x.name_en).join(", "),12pt,latin-serif));v(5pt)}
  if p(s("abstract-en")){par([#strong[Abstract:] #s("abstract-en")])}
  if meta.keywords_en_list.len()>0{par([#strong[Keywords:] #meta.keywords_en_list.join("; ")])}
 }
 }
 context{
  if measure(endmatter,width:472.6pt).height > 648pt {set page(columns:1);endmatter}
  else if endmatter!=[]{place(bottom,scope:"parent",float:true,clearance:0pt,endmatter)}
 }
}
