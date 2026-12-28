#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let manual-and-structured-bib(slots, mode:"grid",entries:(),hanging-indent:2em,leading:auto,entry-spacing:auto)={
  let manual = slots.at("bib_manual", default: none)
  if manual != none {
    set par(first-line-indent: 0pt)
    set par(hanging-indent: hanging-indent) if mode == "hanging"
    set par(leading: leading) if leading != auto
    set par(spacing: entry-spacing) if entry-spacing != auto
    manual
  }
  if entries.len()>0{oni-bib-default(mode:mode,entries:entries,hanging-indent:hanging-indent,leading:leading,entry-spacing:entry-spacing)}
}
#let oni-template(meta:(:),slots:(:))={
 show: oni-academic-defaults
 let ok(v)=v!=none and v!="" and v!=[]
 let m(k)=meta.at(k,default:none)
 let s(k)=slots.at(k,default:[])
 let authors=if meta.is_blind{()}else{meta.authors}
 let selected=(:)
 if ok(m("main_units")){
  for l in m("main_units").split("\n"){
   let words=l.split("=")
   if words.len()>1{selected.insert(words.first(),words.slice(1).join("="))}
  }
 }
 let use-units(a)={
  let avail=a.affiliation_list.map(u=>u.name).filter(ok).dedup()
  let one=selected.at(a.name,default:none)
  if one in avail{(one,)}else{avail}
 }
 let all-units=authors.map(use-units).flatten().dedup()
 let unit-no(u)=all-units.position(x=>u==x)+1
 let contact=if authors.len()>1{authors.slice(1).find(a=>a.name==m("corresponding"))}
 let face(v,z,font:zh-serif,bold:false)=text(font:font,size:z,top-edge:z,bottom-edge:0pt,weight:if bold{"bold"}else{"regular"},v)
 let black(v)=text(font:zh-sans,weight:"bold",v)
 let mid(x,above:0pt,below:0pt)=block(width:100%,sticky:true,above:above,below:below,{
  set par(first-line-indent:0pt,justify:false)
  align(center,x)
 })
 set page(width:210mm,height:285mm,margin:(x:72.8pt,top:83pt,bottom:78pt),header:none,footer:none,numbering:none)
 set text(font:zh-serif,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt,lang:"zh")
 set par(first-line-indent:(amount:2em,all:true),leading:5.5pt,spacing:5.5pt,justify:true)
 let cat=if ok(m("data_note_numbers")){m("data_note_numbers").split(regex("[,，、;； \n]+"))}else{()}
 let seq=counter("jae-note")
 let mark-no(mark)={
  let seen=query(selector(<jae-page-marks>).before(mark.location(),inclusive:false))
  let k=seen.filter(z=>z.location().page()==mark.location().page() and z.value.last()==mark.value.last()).len()+1
  if mark.value.last(){numbering("①",k)}else{"*"*k}
 }
 let clean-note(t)={
  if t.func()==text{text(t.text.replace(regex("[.。．]$"),""))}
  else if t.has("children") and t.children.len()>0{t.children.slice(0,-1).join()+clean-note(t.children.last())}
  else{t}
 }
 set footnote.entry(separator:line(length:32%,stroke:.36pt),clearance:6pt,gap:2.5pt,indent:0pt)
 show footnote.entry:e=>context {
  let at=e.note.location()
  let p=query(<jae-page-marks>).find(x=>x.value.first()==at)
  set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  face([#face(if p==none{"*"}else{mark-no(p)},6.5pt)#h(.6em)#if p==none{e.note.body}else{clean-note(e.note.body)}],7.5pt)
 }
 let hfmt=("一、","（一）","1","（1）")
 set heading(numbering: (..n) => numbering(hfmt.at(calc.min(n.pos().len(),4)-1),n.pos().last()), supplement: [节])
 show heading:item=>{
  let j=calc.min(item.level,4)-1
  context {
   let label=if item.numbering==none {[]} else {numbering(item.numbering,..counter(heading).at(item.location()))}
   let word=[#label#h(.52em)#item.body]
   if j==0{mid(face(word,16pt,font:zh-sans,bold:true),above:13pt,below:7pt)}
   else if j==1{block(width:100%,above:8pt,below:5.5pt,sticky:true,pad(left:21pt,face(word,10.5pt,font:zh-sans,bold:true)))}
   else{word;h(.65em)}
  }
 }
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):set figure.caption(position:top)
 set figure.caption(separator:h(.65em))
 show figure.caption:set align(center)
 show figure.caption:set text(font:zh-sans,size:9pt,top-edge:9pt,bottom-edge:0pt,weight:"bold")
 show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
 show figure.caption.where(position:top):set block(sticky:true)
 set table(stroke:none,align:left,inset:(x:3pt,y:2.5pt))
 show table.cell:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
 show table.cell:x=>{
  if x.y>0 and x.body.func()==text and x.body.text.match(regex("^[+-]?[0-9]+([.][0-9]+)?$"))!=none{
   let v=x.body.text.split(".")
   grid(columns:(1fr,1fr),align:(right,left),text(v.first()),if v.len()>1{text("."+v.last())}else{[]})
  }else{x}
 }
 show table:x=>{
  let h=x.children.at(0,default:none)
  if h!=none and h.func()==table.header and not x.children.any(c=>c.func() in (table.hline,table.vline)){
   table(columns:x.columns,align:(col,row)=>if row==0{center}else{left},inset:x.inset,table.header(table.hline(stroke:.76pt),..h.children,table.hline(stroke:.45pt)),..x.children.slice(1),table.hline(stroke:.76pt))
  }else{x}
 }
 set math.equation(numbering:"（1）")
 show math.equation.where(block:true):e=>pad(left:21pt,right:21pt,e)
 let front=()
 if not meta.is_blind and ok(m("funding")){front.push([项目来源：#m("funding")])}
 if contact!=none{front.push([#contact.name 为本文通讯作者])}
 v(45pt)
 mid([#face(meta.title,24pt,font:zh-sans,bold:true)#if front.len()>0{footnote(numbering:_=>text("*"),front.join("；"))}],below:7pt)
 if ok(m("subtitle")){mid(face(m("subtitle"),14pt,font:zh-fangsong),above:8pt,below:11pt)}
 if authors.len()>0{
  mid(face(authors.map(a=>{
   let u=use-units(a)
   [#a.name#if all-units.len()>1 and u.len()>0{super(u.map(x=>str(unit-no(x))).join(","))}]
  }).join("　"),14pt,font:zh-kai),above:8pt,below:6pt)
  if all-units.len()>0{mid(face([（#all-units.map(u=>[#if all-units.len()>1{super(str(unit-no(u)))}#u]).join("；")）],10.5pt),below:13pt)}
 }
 v(12pt)
 {
  set text(font:zh-kai)
  if ok(s("abstract")){par([#black[摘要：]#s("abstract")])}
  if meta.keywords_list.len()>0{par([#black[关键词：]#meta.keywords_list.join("；")])}
 }
 v(6pt)
 {
  show footnote:x=>{
   seq.step()
   context {[#metadata((x.location(),str(seq.get().first()) in cat)) <jae-page-marks>]}
   context {
    let mark=query(<jae-page-marks>).find(y=>y.value.first()==x.location())
    if mark!=none{[#text("\u{2060}")#super(mark-no(mark))]}
   }
  }
  oni-run-in-headings(s("body"), levels: (3, 4, 5, 6))
  if ok(s("appendix")){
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
        oni-run-in-headings(appendix-content, levels: (3, 4, 5, 6))
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
 }
 if not meta.is_blind and ok(s("acknowledgements")){par([#black[致谢：]#s("acknowledgements")])}
 if (slots.at("bibliography",default:none) not in (none,[],[ ])){
  block(width:100%,sticky:true,above:10pt,below:4pt,{
   set par(first-line-indent:0pt)
   face([参考文献],9pt,font:zh-sans,bold:true)
  })
  set text(size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
  let xs=slots.bib_entries
  let order(e)=e.at("order",default:e.index)
  let eng=xs.filter(x=>x.lang!="zh").sorted(key:order)
  let han=xs.filter(x=>x.lang=="zh").sorted(key:order)
  manual-and-structured-bib(slots,mode:"hanging",entries:if xs.any(e=>e.label!=none){xs}else{eng+han},hanging-indent:15pt,leading:6pt,entry-spacing:6pt)
 }
 if ok(m("title_en")) or ok(s("abstract-en")) or meta.keywords_en_list.len()>0{
  v(15pt)
  set text(font:latin-serif,lang:"en")
  if ok(m("title_en")){mid(face(m("title_en"),16pt,font:latin-serif,bold:true),below:13pt)}
  let en=authors.map(x=>x.at("name_en",default:none)).filter(ok)
  if en.len()>0{mid(face(en.join(", "),12pt,font:latin-serif),below:9pt)}
  if ok(s("abstract-en")){par([#strong[Abstract: ]#s("abstract-en")])}
  if meta.keywords_en_list.len()>0{par([#strong[Keywords: ]#meta.keywords_en_list.join("; ")])}
 }
}
