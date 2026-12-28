#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  // Notes in the front matter remain readable without relying on page-bottom
  // placement inside a floating full-width block.
  let abstract-note(c, en:false) = {
    show footnote: note => if en {[(#note.body)]} else {[（#note.body）]}
    c
  }
  let contains-note(c) = if c in (none,[],[ ],"") {false}
    else if c.func() == footnote {true}
    else if c.has("children") {c.children.any(contains-note)}
    else if c.has("body") {contains-note(c.body)}
    else {false}
  let slots = slots
  for k in ("abstract","abstract-en") {
    let c = slots.at(k,default:none)
    if contains-note(c){slots.insert(k,abstract-note(c,en:k=="abstract-en"))}
  }

  show figure.where(kind:image,placement:none):set block(above:15.72pt,below:15.72pt)
  show figure.where(kind:image):it=>context{
    if it.placement!=none{set place(clearance:calc.max((15.72pt).to-absolute(),place.clearance.to-absolute()));it}else{it}
  }
 show: oni-academic-defaults
 let a=if meta.is_blind{()}else{meta.authors}
 let f(k)=meta.at(k,default:none)
 let s(k)=slots.at(k,default:[])
 let p(v)=v!=none and v!="" and v!=[]
 let w=10.29pt
 let g=5.45pt
 let mini=8.8pt
 let black(x)=text(font:zh-sans,weight:"bold",x)
 let linebox(x,size:w,font:zh-serif,weight:"regular",above:0pt,below:0pt)=block(width:100%,sticky:true,above:above,below:below,{
  set par(first-line-indent:0pt,leading:g,spacing:g,justify:false)
  align(center,text(font:font,weight:weight,size:size,top-edge:size,bottom-edge:0pt,x))
 })
 let raw=a.map(x=>x.affiliation_list).flatten()
 let units=raw.map(u=>u.name).filter(p).dedup()
 let an(x)=x.affiliation_list.map(u=>u.name).filter(p).dedup()
 let n(u)=str(units.position(v=>v==u)+1)
 let en(u)={
  let v=raw.find(z=>z.name==u and p(z.at("name_en",default:none)))
  if v!=none{v.name_en}
 }
 let author-unit(english:false)={
  let aa=if english{a.filter(x=>p(x.at("name_en",default:none)))}else{a}
  let attached=aa.map(an).flatten().dedup()
  let view=units.filter(u=>u in attached and (not english or p(en(u))))
  if aa.len()>0{
   linebox(aa.map(x=>[#if english{x.name_en}else{x.name}#let us=an(x).filter(u=>u in view)
    #if (units.len()>1 and us.len()>0) or x.name==f("corresponding"){super((if units.len()>1{us.map(n).join(",")}else{""})+if x.name==f("corresponding"){"*"}else{""})}]).join(if english{", "}else{"，"}),size:if english{w}else{11.5pt},font:if english{latin-serif}else{zh-kai},below:7pt)
  }
  if view.len()>0{
   let z=view.map(u=>[#if units.len()>1{n(u)+". "}#if english{en(u)}else{u}]).join(if english{"; "}else{"；"})
   linebox(if english{[(#z)]}else{[（#z）]},size:if english{mini}else{9pt},font:if english{latin-serif}else{zh-serif})
  }
 }
 set document(title:meta.title,author:a.map(x=>x.name))
 set columns(gutter:21pt)
 set page(columns:2,paper:"a4",margin:(left:49pt,right:49pt,top:85pt,bottom:82pt),numbering:none,header:none,footer:none)
 set text(font:zh-serif,size:w,top-edge:w,bottom-edge:0pt,lang:"zh")
 set par(first-line-indent:(amount:2em,all:true),leading:g,spacing:g,justify:true)
 set footnote(numbering:"①")
 set footnote.entry(separator:line(length:29%,stroke:.4pt),clearance:8pt,gap:4pt,indent:0pt)
 show footnote.entry:set text(size:mini,top-edge:mini,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:5.42pt,spacing:5.42pt)
 set heading(numbering:"1.1.1")
 show heading:x=>context{
  let face=if x.level==2{zh-kai}else if x.level <= 3{zh-sans}else{zh-serif}
  block(sticky:true,above:if x.level==1{7pt}else{4pt},below:4pt,{
   set par(first-line-indent:0pt,leading:g,spacing:g)
   text(font:face,weight:if x.level==1{"bold"}else{"regular"},[
    #if x.level <= 3 and x.numbering!=none{counter(heading).display(x.numbering);h(.65em)}
    #x.body
   ])
  })
 }
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):set figure.caption(position:top)
 set figure.caption(separator:[#h(1em)])
 show figure.caption:set align(center)
 show figure.caption.where(position:top):set block(sticky:true)
 show figure.caption:set text(font:zh-sans,weight:"bold",size:mini,top-edge:mini,bottom-edge:0pt)
 show figure.caption:set par(first-line-indent:0pt,leading:4.3pt,spacing:4.3pt)
 set table(align:center,stroke:none,inset:(x:3pt,y:2.5pt))
 show table.cell:set text(size:mini,top-edge:mini,bottom-edge:0pt)
 show table.cell:set par(first-line-indent:0pt,leading:4.3pt,spacing:4.3pt)
 show table:t=>{
  let h=t.children.at(0,default:none)
  if h!=none and h.func()==table.header and not t.children.any(q=>q.func() in (table.hline,table.vline)){
   table(columns:t.columns,align:t.align,inset:t.inset,table.header(table.hline(stroke:.7pt),..h.children,table.hline(stroke:.42pt)),..t.children.slice(1),table.hline(stroke:.7pt))
  }else{t}
 }
 set math.equation(numbering:"(1)")
 let title-notes=if not meta.is_blind{
  let notes=()
  if p(f("funding")){notes.push([#black[基金项目：]#f("funding")])}
  if p(f("email")){notes.push([#black[通讯作者：]#f("email")])}
  if notes.len()>0{notes.map(par).join()}
 }
 let front={
 v(26pt)
 linebox(meta.title,size:18pt,font:zh-sans,weight:"bold",below:12pt)
 if p(f("subtitle")){linebox(f("subtitle"),size:14pt,font:zh-sans,below:10pt)}
 author-unit()
 v(12pt)
 pad(x:26pt,{
  set text(font:zh-kai,size:mini,top-edge:mini,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:5.2pt,spacing:5.2pt,justify:true)
  if p(s("abstract")){[#black[摘　要：]#s("abstract")]}
  if meta.keywords_list.len()>0{par([#black[关键词：]#meta.keywords_list.join("；")])}
 })
 let checked=f(if meta.is_blind{"check_blind"}else{"check_named"})
 if p(checked){
  block(sticky:true,above:8pt,below:5pt,align(center,black[《心理学探新》论文自检报告]))
  set par(first-line-indent:0pt)
  for ln in checked.split("\n"){if p(ln){par(text(ln))}}
 }

 v(12pt)
 }
 let notes-panel=if title-notes not in (none,[]){block(width:100%,{line(length:29%,stroke:.4pt);set text(size:mini,top-edge:mini,bottom-edge:0pt);set par(first-line-indent:0pt,leading:5.42pt,spacing:5.42pt);title-notes})}else{[]}
 context{
  if measure(front,width:497.3pt).height+measure(notes-panel,width:497.3pt).height+16pt>674.9pt{
   set page(columns:1)
   front
   notes-panel
   set page(columns:2)
  }else{
   place(top,scope:"parent",float:true,clearance:0pt,front)
   if notes-panel!=[]{place(bottom,scope:"parent",float:true,clearance:8pt,notes-panel)}
  }
 }
 {
  s("body")
  if not meta.is_blind and p(s("acknowledgements")){block(sticky:true,above:g,black[致谢]);s("acknowledgements")}
  if slots.bibliography not in (none,[]){
   block(sticky:true,above:g,below:4pt,align(center,black[参考文献]))
   set text(size:mini,top-edge:mini,bottom-edge:0pt)
   {set par(first-line-indent:0pt);slots.at("bib_manual", default: none)}
   let zh=slots.bib_entries.filter(x=>x.lang=="zh")
   let foreign=slots.bib_entries.filter(x=>x.lang!="zh")
   oni-bib-default(mode:"hanging",entries:zh+foreign,hanging-indent:17.6pt,leading:5pt,entry-spacing:5pt)
  }
 }
 let back={
 if p(f("title_en")) or p(s("abstract-en")) or meta.keywords_en_list.len()>0{
  v(15pt)
  if p(f("title_en")){linebox(f("title_en"),size:12pt,font:latin-serif,weight:"bold",below:9pt)}
  author-unit(english:true)
  v(10pt)
  pad(x:18pt,{
   set text(font:latin-serif,size:mini,top-edge:mini,bottom-edge:0pt,lang:"en")
   set par(first-line-indent:0pt,leading:5.4pt,spacing:5.4pt,justify:true)
   if p(s("abstract-en")){[#strong[Abstract:] #s("abstract-en")]}
   if meta.keywords_en_list.len()>0{par([#strong[Key words:] #meta.keywords_en_list.join("; ")])}
  })
 }
 if p(s("appendix")){
    let appendix-content = s("appendix")
    context {
      let heading-before = counter(heading).get()
      let image-before = counter(figure.where(kind:image)).get()
      let table-before = counter(figure.where(kind:table)).get()
      let equation-before = counter(math.equation).get()
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        let appendix-number(..nums) = {
          let ns = nums.pos()
          if ns.len() == 1 { "附录 "+numbering("A",ns.first()) }
          else { numbering("A.1",..ns) }
        }
        let appendix-item-number(n) = numbering("A",calc.max(1,counter(heading).get().first()))+str(n)
        set heading(numbering:appendix-number,supplement:[附录])
        set figure(numbering:appendix-item-number)
        show figure.where(kind:image):set figure(numbering:appendix-item-number)
        show figure.where(kind:table):set figure(numbering:appendix-item-number)
        set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show math.equation.where(block:true):set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show heading.where(level:1): h=>{
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          h
        }
        let appendix-children=appendix-content.fields().at("children",default:(appendix-content,))
        if not appendix-children.any(x=>x.func()==heading and x.fields().at("depth",default:0)==1) {
          heading(numbering:none)[附录 A]
        }
        appendix-content
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
 }
 if back!=[]{
  set page(columns:1)
  back
 }
}
