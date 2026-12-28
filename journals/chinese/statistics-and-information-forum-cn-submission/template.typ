#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show figure.where(kind: image): it => context {
    let step = text.size + par.leading
    if it.placement == none {
      set block(above: step, below: step);it
    } else {
      set place(clearance: calc.max(step.to-absolute(), place.clearance.to-absolute()))
      it
    }
  }
 show: oni-academic-defaults
 let named=not meta.is_blind
 let a=if named{meta.authors}else{()}
 let units=a.map(x=>x.affiliation_list).flatten()
 let listed=units.map(x=>x.name).filter(x=>x!=none and x!="").dedup()
 let present(v)=v!=none and v!="" and v!=[]
 let f(k)=meta.at(k,default:none)
 let slot(k)=slots.at(k,default:[])
 let tr(v)={
  let e=units.find(u=>u.name==v and present(u.at("name_en",default:none)))
  if e!=none{e.name_en}
 }
 let authors(en:false)={
  let field=if en{"name_en"}else{"name"}
  let rows=a.filter(x=>present(x.at(field,default:none)))
  let active=rows.map(x=>x.affiliation_list).flatten().map(v=>v.name).dedup()
  if rows.len()>0{
   align(center,block(above:5pt,below:7pt,text(font:if en{latin-serif}else{zh-kai},size:if en{10.5pt}else{13pt},rows.map(x=>{
    let nums=x.affiliation_list.map(z=>z.name).dedup().filter(z=>z in listed and (not en or tr(z)!=none)).map(z=>numbering("a",listed.position(c=>c==z)+1))
    [#x.at(field)#if listed.len()>1 and nums.len()>0{super(nums.join(","))}]
   }).join(if en{", "}else{"，"}))))
   let output=listed.enumerate().map(((i,x))=>{
    let label=if en{tr(x)}else{x}
    if present(label) and x in active{[#if listed.len()>1{[#numbering("a",i+1). ]}#label]}
   }).filter(x=>x!=none)
   if output.len()>0{align(center,block(above:0pt,below:8pt,if en{[(#output.join("; "))]}else{[（#output.join("；")）]}))}
  }
 }
 let field(label,v)=if present(v){block(above:4pt,below:3pt,[#strong(label)#v])}
 let H(x)=block(sticky:true,above:8pt,below:4pt,text(font:zh-sans,size:11pt,weight:"bold",x))
 set page(paper:"a4",margin:(x:31.75mm,y:25.4mm),header:none,footer:none,numbering:none)
 set document(title:meta.title,author:a.map(x=>x.name))
 set text(font:(latin-serif,zh-serif).flatten(),size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
 set par(leading:3.6pt,spacing:3.6pt,justify:true,first-line-indent:(amount:2em,all:true))
 set footnote(numbering:"（1）")
 set footnote.entry(separator:line(length:25%,stroke:.45pt),clearance:6pt,gap:4.5pt,indent:0pt)
 show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show footnote.entry:set par(leading:3.6pt,spacing:3.6pt,first-line-indent:0pt)
 set heading(numbering:(..p)=>{
  let a=p.pos(); let n=a.last()
  numbering(("一、","（一）","1.","（1）").at(calc.min(a.len()-1,3)),n)
 })
 show heading:it=>context{
  let name=if it.numbering==none{it.body}else{[#counter(heading).display(it.numbering)#it.body]}
  if it.level==1{
   block(width:100%,sticky:true,above:10pt,below:7pt,align(center,text(font:zh-kai,size:14pt,name)))
  }else{
   block(width:100%,sticky:true,above:7pt,below:5pt,[#h(2em)#name])
  }
 }
 set math.equation(numbering:"(1)")
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure.caption(position:top)
 set figure.caption(separator:[#h(.5em)])
 show figure.caption:set align(center)
 show figure.caption:set par(justify:false,first-line-indent:0pt,leading:3pt,spacing:3pt)
 show figure.caption:set text(size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
 set table(stroke:none,inset:(x:4pt,y:3pt))
 show table:set text(size:10.5pt)
 show table:t=>{
  let h=t.children.at(0,default:none)
  if h!=none and h.func()==table.header and not t.children.any(e=>e.func() in (table.hline,table.vline)){
   table(columns:t.columns,align:t.align,inset:t.inset,table.header(table.hline(stroke:.75pt),..h.children,table.hline(stroke:.45pt)),..t.children.slice(1),table.hline(stroke:.75pt))
  }else{t}
 }
 let full-title(t,sz:16pt,face:zh-sans)={
  set text(font:face,size:sz,weight:"bold",top-edge:sz,bottom-edge:0pt)
  set par(leading:6pt,spacing:6pt,first-line-indent:0pt,justify:false)
  align(center,block(sticky:true,below:9pt,t))
 }
 let identity=if named and (present(f("submitted")) or present(f("funding")) or present(f("bio")) or present(f("contributions")) or present(slot("acknowledgements"))){
  [
   #field("收稿日期：",f("submitted"))
   #field("基金项目：",f("funding"))
   #field("作者简介：",f("bio"))
   #field("作者贡献：",f("contributions"))
   #field("致谢：",slot("acknowledgements"))
  ]
 }
 if identity!=none{
  full-title([#meta.title#footnote(numbering:n=>[﹡],identity)])
  counter(footnote).update(0)
 }else{full-title(meta.title)}
 if named{authors()}
 {
  set text(size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  set par(leading:5.1pt,spacing:5.1pt,first-line-indent:(amount:2em,all:true))
  field("摘要：",slot("abstract"))
  if meta.keywords_list.len()>0{field("关键词：",meta.keywords_list.join("；"))}
  if present(f("clc")) or present(f("doc_code")){
   block([#if present(f("clc")){[#strong([中图分类号：])#f("clc")]}#h(2em)#if present(f("doc_code")){[#strong([文献标志码：])#f("doc_code")]}])
  }
  if named{
   set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
   set par(first-line-indent:0pt)
   field("引用格式：",f("cite_cn"))
   field("Citation Form: ",f("cite_en"))
  }
 }
 slots.body
 if present(slot("appendix")){
    let appendix-content = slot("appendix")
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
 if slots.at("bibliography",default:none) not in (none,[],[ ]){H[参考文献];slots.bibliography}
 {
  set text(font:latin-serif,lang:"en",size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  set par(leading:4pt,spacing:4pt,first-line-indent:0pt)
  if present(f("title_en")){v(8pt);full-title(f("title_en"),sz:12pt,face:latin-serif)}
  if named{authors(en:true)}
  field("Abstract: ",slot("abstract-en"))
  if meta.keywords_en_list.len()>0{field("Keywords: ",meta.keywords_en_list.join("; "))}
 }
}
