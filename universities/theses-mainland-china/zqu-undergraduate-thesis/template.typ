#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let rehead(source,body,level:1,outlined:true,bookmarked:auto)={
    if source==none {heading(level:level,numbering:none,outlined:outlined,bookmarked:bookmarked,body)}else{
      let fields=source.fields()
      let tag=fields.remove("label",default:none)
      let old-body=fields.remove("body")
      let old-depth=fields.remove("depth",default:none)
      fields.insert("level",level)
      fields.insert("numbering",none)
      fields.insert("outlined",outlined)
      if bookmarked!=auto{fields.insert("bookmarked",bookmarked)}
      let hd=heading(..fields,body)
      if tag==none{hd}else{[#hd#tag]}
    }
  }

  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let q(k)=k in slots
  let blind=meta.is_blind
  let ns=if blind{()}else{meta.authors.map(a=>a.name)}
  let val(k)=if blind{""}else{g(k)}
  let face=latin-serif+zh-serif
  let sheet=(paper:"a4",margin:(top:25mm,bottom:25mm,left:25mm,right:20mm),numbering:none)
  let new()=pagebreak(weak:true)
  let paint(c,n:12pt,f:face,w:"regular",l:6pt)={
    set text(font:f,size:n,weight:w,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:l,spacing:l,justify:false)
    c
  }
  let cen(c,..a)=align(center,paint(c,..a))
  let leaf(c)=page(..sheet,header:none,footer:none,c)
  set document(title:meta.title,author:ns)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt,lang:"zh")
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  if not blind and g("cover_pdf")!=""{oni-embed-pdf-pages(g("cover_pdf"),pages:(1,))}
  else{leaf({
    v(18mm)
    cen([肇庆学院],n:28pt,f:zh-sans,w:"bold")
    v(12mm);cen([本科毕业论文（设计）],n:26pt,f:zh-sans,w:"bold")
    v(1fr);cen(meta.title,n:22pt,w:"bold")
    
    v(1fr)
    let fld(c)=block(width:100%,stroke:(bottom:.4pt),inset:(bottom:3pt),cen(c,n:14pt,l:5pt))
    align(center,block(width:91%,grid(columns:(40mm,1fr),row-gutter:10pt,
      ..(([学　　院],val("college")),([专　　业],g("major")),([班　　级],val("class_name")),([学　　号],val("student_id")),([姓　　名],ns.join("、")),([指导教师],val("advisor")),).map(((l,c))=>(paint(l,n:14pt,w:"bold"),fld(c))).flatten())))
    v(1fr)
    if val("completion")!=""{cen(val("completion"),n:14pt)}
  })}
  if not blind and g("originality_pdf")!=""{oni-embed-pdf-pages(g("originality_pdf"),pages:(1,))}
  else if not blind and q("originality"){leaf({
    v(10mm);cen([毕业论文原创性声明],n:16pt,f:zh-sans,w:"bold");v(2em)
    set text(size:14pt);set par(leading:7pt,spacing:7pt)
    slots.at("originality")
    v(2em);[论文作者签名：　　　　　　　日期：]
  })}
  let nodes(x)=if x.func()==[].func(){x.children}else{(x,)}
  let is-root(x)=x.func()==heading and x.depth==1
  let body=nodes(slots.body)
  let headline(c,listed:true)={new();heading(c,numbering:none,outlined:listed)}
  let ftr=context cen(counter(page).display("1"),n:9pt,f:latin-serif)
  set page(..sheet,header:none,footer:none)
  let mark(..xs)={
    let a=xs.pos()
    if g("division")=="arts"{numbering(("一、","（一）","1.","(1)").at(calc.min(a.len(),4)-1),a.last())}else{numbering("1.1",..a)}
  }
  set heading(numbering:mark)
  show heading:it=>{
    let v=it.level
    let x=context if it.numbering!=none{[#counter(heading).display(it.numbering)#h(if v==1{1em}else{.5em})]}
    let size=if it.numbering==none{14pt}else{(14pt,12pt,12pt,12pt).at(calc.min(v,4)-1)}
    let line=paint([#x#it.body],n:size,f:zh-sans+latin-serif,w:"bold",l:if v==1{6pt}else{size/2})
    block(width:100%,above:6pt,below:if v==1{6pt}else{6pt},sticky:true,
      if v==1 and it.body==[致谢]{align(center,line)}
      else if v>=4 and false{pad(left:24pt,line)}else{line})
  }
  let kw(k,english:false)={
    let a=if english{meta.keywords_en_list}else{meta.keywords_list}
    if a.len()>0{
      parbreak()
      [#text(k,weight:"bold",font:if english{latin-serif}else{zh-sans})#a.join(if english{"; "}else{"；"})]
    }
  }
  
  if body.any(is-root) or q("appendix"){new();cen([目　录],n:18pt,f:zh-sans,w:"bold");v(1em);outline(title:none,depth:3,indent:1em)}
  new()
  set page(..sheet,header:none,footer:context cen(counter(page).display("1"),n:10.5pt,f:latin-serif),header-ascent:10mm,footer-descent:7.5mm)
  counter(page).update(1)
  cen(meta.title,n:18pt,f:zh-sans,w:"bold")
  if q("abstract"){
    v(1em)
    block({set par(first-line-indent:0pt);[#text([摘　　要：],font:zh-sans,weight:"bold")#slots.abstract];kw([关键词：])})
  }
  v(1em)
  let pics=figure.where(kind:image)
  let tabs=figure.where(kind:table)
  set figure.caption(separator:h(1em))
  show pics:set figure(supplement:[图])
  show tabs:set figure(supplement:[表])
  show tabs:set figure.caption(position:top)
  show figure.caption:set text(size:10.5pt,font:zh-sans+latin-serif)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  show table:set text(size:9pt,font:face)
  show table:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  show tabs: f=>{
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(x=>x.func()==table.hline){
        table(columns:it.columns,align:it.align,stroke:none,inset:(x:3pt,y:4pt),
          table.header(table.cell(colspan:it.columns.len(),inset:0pt,context if here().page()>f.location().page(){
            align(right,paint([续表#numbering(f.numbering,..counter(tabs).at(f.location()))],n:10.5pt,f:zh-sans+latin-serif));v(5pt)
          }),table.hline(stroke:1.35pt),..h.children,table.hline(stroke:.65pt)),
          ..it.children.slice(1),table.hline(stroke:1.35pt))
      }else{it}
    }
    f
  }
  set footnote(numbering:i=>if i<=20{str.from-unicode(0x245f+i)}else{str(i)})
  show footnote.entry:set text(size:9pt,font:face)
  let reset()={counter(pics).update(0);counter(tabs).update(0);counter(math.equation).update(0)}
  let ch=0
  for c in body{
    if is-root(c){ ch+=1; c}
    else{
      set math.equation(numbering:i=>[（式 #i）],number-align:right)
      c
    }
  }
  if q("conclusion"){headline([结论]);slots.conclusion}
  if slots.bibliography!=none and slots.bibliography!=[]{headline([参考文献]);render-bib(slots.bibliography,size:12pt,leading:6pt,entry-spacing:6pt)}
  if q("abstract-en"){
    if g("title_en")!=""{cen(g("title_en"),n:18pt,f:latin-serif,w:"bold")}
    set text(font:latin-serif);set par(first-line-indent:0pt)
    [#strong([Abstract: ])#slots.at("abstract-en")];kw([Key words: ],english:true)
  }
  if not blind and q("acknowledgements"){headline([致谢]);slots.acknowledgements}
  
  if q("appendix"){
    let a=0
    let content=nodes(slots.appendix)
    let first=content.position(is-root)
    if first==none{headline([附录 A]);a+=1;reset()}
    else if first>0{let intro=content.slice(0,first);let anchor=if intro.len()>0 and repr(intro.last().func())=="context"{(intro.pop(),)}else{()};content=anchor+(content.at(first),)+intro+content.slice(first + 1)}
    for t in content{
      if is-root(t){a+=1;new();rehead(t,[附录 #numbering("A",a)#h(.6em)#text(size:0pt)[ ]#t.body]);reset()}
      else{
        let f=numbering("A",calc.max(1,a))
        set figure(numbering:i=>[#f#i])
        set math.equation(numbering:i=>[（式 #f#i）],number-align:right)
        t
      }
    }
  }
}
