#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
 show: oni-academic-defaults
 let named=not meta.is_blind
 let a=if named{meta.authors}else{()}
 let units=a.map(x=>x.affiliation_list).flatten()
 let listed=units.map(x=>x.name).filter(x=>x!=none and x!="").dedup()
 let present(v)=v!=none and v!="" and v!=[]
 let f(k)=meta.at(k,default:none)
 let slot(k)=slots.at(k,default:[])
 let authors(en:false,note:none)={
  let field=if en{"name_en"}else{"name"}
  let rows=a.filter(x=>present(x.at(field,default:none)))
  if rows.len()>0{
   align(center,block(above:0pt,below:0pt,text(font:if en{latin-serif}else{zh-kai},size:if en{10.5pt}else{12pt},rows.map(x=>{
     let n=x.at(field)
    if not en and n.clusters().len()==2{n.clusters().join("　")}else{n}
   }).join(if en{", "}else{"　"})+if note!=none{footnote(numbering:n=>[ #h(0pt)],note)})))

  }
 }
 let field(label,v,fang:false)=if present(v){
  par([#text(font:zh-sans,weight:"bold",label)#if fang{text(font:zh-fangsong,v)}else{v}])
 }
 let H(x)=block(width:100%,sticky:true,above:8pt,below:4pt,align(center,text(font:zh-sans,size:9pt,weight:"bold",x)))
 set page(paper:"a4",margin:(x:25.01mm,y:18.01mm),header:counter(footnote).update(0),footer-descent:20pt,numbering:"1",number-align:center)
 set document(title:meta.title,author:a.map(x=>x.name))
 set text(font:(latin-serif,zh-serif).flatten(),size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
 set par(leading:5.1pt,spacing:5.1pt,justify:true,first-line-indent:(amount:2em,all:true))
 set footnote(numbering:"①")
 set footnote.entry(separator:line(length:25%,stroke:.45pt),clearance:6pt,gap:4.5pt,indent:18pt)
 show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show footnote.entry:set par(leading:5.1pt,spacing:5.1pt,first-line-indent:0pt)
 set heading(numbering:(..p)=>{
  let a=p.pos(); let n=a.last()
  numbering(("一、","（一）","1.","（1）").at(calc.min(a.len()-1,3)),n)
 })
 show heading:it=>{
  if it.level==1{
   context {
    let title=if it.numbering==none{it.body}else{[#counter(heading).display(it.numbering)#it.body]}
    block(width:100%,sticky:true,above:5.1pt,below:5.1pt,align(center,text(font:zh-serif,size:12pt,weight:"regular",title)))
   }
  }else if it.level>=4{
   context [#counter(heading).display(it.numbering)#it.body]
  }else{
   block(sticky:true,above:5.1pt,below:5.1pt,context{
    let title=if it.numbering==none{it.body}else{[#counter(heading).display(it.numbering) #it.body]}
    [#h(2em)#text(size:10.5pt,title)]
   })
  }
 }
 set math.equation(numbering:"(1)")
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure.caption(position:top)
 set figure.caption(separator:[#h(1em)])
 show figure.caption:set align(center)
 show figure.caption:set par(justify:false,first-line-indent:0pt,leading:3pt,spacing:3pt)
 show figure.caption:set text(font:zh-sans,size:9pt,weight:"bold",top-edge:9pt,bottom-edge:0pt)
 set figure(gap:8pt)
 set table(stroke:none,inset:(x:4pt,y:3pt))
 show table:set text(font:zh-fangsong,size:9pt)
 show table:t=>{
  let h=t.children.at(0,default:none)
  if h!=none and h.func()==table.header and not t.children.any(e=>e.func() in (table.hline,table.vline)){
   table(columns:t.columns,align:t.align,inset:t.inset,table.header(table.hline(stroke:.75pt),..h.children,table.hline(stroke:.45pt)),..t.children.slice(1),table.hline(stroke:.75pt))
  }else{t}
 }
 let full-title(t,sz:22pt,face:zh-sans,b:"regular")={
  set text(font:face,size:sz,weight:b,top-edge:sz,bottom-edge:0pt)
  set par(leading:6pt,spacing:6pt,first-line-indent:0pt,justify:false)
  align(center,block(sticky:true,below:9pt,t))
 }
 full-title(meta.title)
 if present(f("subtitle")){full-title([——#f("subtitle")],sz:12pt,face:zh-fangsong)}
 if named and a.len()>0{
  v(15.6pt)
  let note=if present(f("submitted")) or present(f("funding")) or present(f("bio")) or present(slot("acknowledgements")) or listed.len()>0{
   [
    #if present(f("submitted")){field("收稿日期：",f("submitted"))}
    #if present(f("funding")){field("基金资助：",f("funding"))}
    #if present(f("bio")){field("作者简介：",f("bio"))}
    #if present(slot("acknowledgements")){field("致谢：",slot("acknowledgements"))}
    #let org=a.map(v=>v.affiliation_list.map(u=>u.name).dedup().join("、"))
    #if not present(f("bio")) and org.any(v=>v!=""){
     field("作者简介：",a.enumerate().filter(((i,v))=>org.at(i)!="").map(((i,v))=>v.name+"，"+org.at(i)).join("；"))
    }
   ]
  }
  authors(note:note)
  if note!=none{counter(footnote).update(0)}
  v(15.6pt)
 }
 if not named or a.len()==0{v(15.6pt)}
 field("摘 要：",slot("abstract"),fang:true)
 if meta.keywords_list.len()>0{field("关键词：",meta.keywords_list.join("；"),fang:true)}
 if present(f("clc")) or present(f("doc_code")){
  par([#if present(f("clc")){[#strong([中图分类号：])#f("clc")]} #h(1.5em)#if present(f("doc_code")){[#strong([文献标识码：])#f("doc_code")]} #h(1.5em)#strong([文章编号：])])
 }
 v(15.6pt)
 let blocks=slots.body.fields().at("children",default:())
 if blocks.len()==0{slots.body}else{
  let pending=false
  for (i,x) in blocks.enumerate(){
   if pending and x.func()==parbreak{
    let next=blocks.slice(i+1).find(y=>repr(y.func()) not in ("metadata","context","space"))
    if next!=none and repr(next.func()) in ("text","strong","emph","ref","link","styled","sequence"){h(.35em)}else{x}
    pending=false
   }else{
    x
    if repr(x.func()) not in ("metadata","context","space"){
     pending=x.func()==heading and x.fields().at("depth",default:1)>=4
    }
   }
  }
 }
 if slots.at("bibliography",default:none) not in (none,[],[ ]){
  v(15.6pt);H[\[参考文献\]]
  set par(first-line-indent:0pt,hanging-indent:0pt)
  {set text(size:9pt,top-edge:9pt,bottom-edge:0pt);set par(first-line-indent:0pt,spacing:6.1pt);(slots.at("bib_manual", default: none))}
  for (j,e) in (if slots.bib_entries.any(e=>e.label!=none){slots.bib_entries}else{slots.bib_entries.sorted(key:e=>e.at("order",default:e.index))}).enumerate(){
   set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
   block(width:100%,breakable:true,below:6.1pt,{
    if e.target!=none{[#metadata(none)#label(e.target)]}
    [#if e.label!=none{[#e.label ]}else{("["+str(j+1)+"] ")}#e.body]
   })
  }
 }
 {
  set text(font:latin-serif,size:9pt,lang:"en",top-edge:9pt,bottom-edge:0pt)
  if present(f("title_en")){v(15.6pt);full-title(if present(f("subtitle_en")){f("title_en")+": "+f("subtitle_en")}else{f("title_en")},sz:12pt,face:latin-serif,b:"bold")}
  if named{authors(en:true)}
  field("Abstract: ",slot("abstract-en"))
  if meta.keywords_en_list.len()>0{field("Keywords: ",meta.keywords_en_list.join("; "))}
 }
 if present(slot("appendix")){{
      let ap-content=slot("appendix")
      let ap-items=ap-content.fields().at("children",default:(ap-content,))
      let ap-has-title=ap-items.any(x=>x.func()==heading and x.depth==1)
      counter(heading).update(0)
      let ap-heading(..ns)={
        let nums=ns.pos()
        if nums.len()==1 {[附录 #numbering("A",nums.first())]}
        else {numbering("A.1",..nums)}
      }
      set heading(numbering:ap-heading,supplement:[附录])
      let render-appendix(run,index)={
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        let ap-number(n)=numbering("A1",index,n)
        show figure.where(kind:image):set figure(numbering:ap-number)
        show figure.where(kind:table):set figure(numbering:ap-number)
        set math.equation(numbering:n=>[(#ap-number(n))])
        run.join()
      }
      if not ap-has-title {
        heading(numbering:none)[附录 A]
        counter(heading).update(1)
        render-appendix(ap-items,1)
      }else{
        let ap-run=()
        let ap-index=1
        let ap-started=false
        for it in ap-items {
          if it.func()==heading and it.depth==1 {
            if ap-started {
              render-appendix(ap-run,ap-index)
              ap-run=()
              ap-index+=1
            }
            ap-started=true
          }
          ap-run.push(it)
        }
        render-appendix(ap-run,ap-index)
      }
    }}
}
