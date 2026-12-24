#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let p(k)=if blind{""}else{g(k)}
  let au=if blind{()}else{meta.authors.map(a=>a.name)}
  let face=latin-serif+zh-serif
  let sans=latin-serif.slice(0,-2)+zh-sans
  let spec=(paper:"a4",margin:(top:30mm,bottom:25mm,left:30mm,right:20mm))
  let new()=pagebreak(weak:true)
  let new-chapter()=new()
  let nodes(x)=if x.func()==[].func(){x.children}else{(x,)}
  let is-chapter(x)=x.func()==heading and x.depth==1
  let clean(c)=page(..spec,header:none,footer:none,numbering:none,c)
  let cen(c,n:12pt,f:face,w:"regular")=align(center,{
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
    text([#c],font:f,size:n,weight:w)
  })
  let fields=(("学 院/系",p("college")),("专业名称",p("major")),("年　　级",p("grade")),
    ("学　　生",au.join("、")),("指导教师",p("advisor")))
  let rule(c,n:11pt)=block(width:100%,stroke:(bottom:.45pt),inset:(bottom:1pt),cen(c,n:n))
  show:oni-academic-defaults
  set document(title:meta.title,author:au)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),spacing:6pt,leading:6pt,justify:true)
  if not blind{clean({
    set par(first-line-indent:0pt,leading:4pt)
    v(10mm)
    grid(columns:(auto,21mm,1fr,auto,30mm),align:bottom,
      text([学校代码],size:10.5pt),rule("10126",n:10.5pt),[],text([学号],size:10.5pt),rule(p("student_id"),n:10.5pt))
    v(31mm);align(center,image("brand.png",width:89mm));v(10mm)
    cen([本科毕业论文（设计）],n:32pt)
    v(13mm);cen(meta.title,n:20pt)
    v(1fr)
    block(inset:(x:28mm),grid(columns:(21mm,1fr),row-gutter:2.5mm,align:bottom,
      ..fields.map(((k,x))=>(text(k,size:13pt),rule(x,n:13pt))).flatten()))
    v(17mm);cen(if g("date")==""{[年　　月　　日]}else{g("date")},n:13pt);v(0mm)
  })}
  let num(..q)=numbering("1.1",..q.pos())
  set heading(numbering:num)
  show heading:it=>{
    let l=it.level
    set text(font:sans,size:(16pt,14pt,12pt,12pt).at(l - 1,default:12pt),weight:"bold")
    set par(first-line-indent:0pt,leading:4pt,justify:false)
    align(if l==1{center}else{left},block(above:9pt,below:9pt,sticky:true,it))
  }
  let folio(loc)={
    let start=query(<imu-body-start>).at(0,default:none)
    loc.page() - (if start==none{loc.page()}else{start.location().page()}) + 1
  }
  let header=context {
    set par(first-line-indent:0pt)
    align(right,text([#metadata(none)<imu-body-start>内蒙古大学本科毕业论文（设计）第 #folio(here()) 页],font:face,size:9pt))
  }
  let sec(t,c,list:true)={new();heading(t,numbering:none,outlined:list);c}
  let abstract(title,content,keys,en:false)={
    new();let f=if en{latin-sans}else{sans}
    if title!=""{
      block(inset:(x:if en{10mm}else{0mm}),cen(if en{upper(title)}else{title},n:22pt,f:f,w:"bold"));v(8pt)
    }
    cen(if en{[Abstract]}else{[摘　要]},n:16pt,f:f,w:"bold");v(10pt)
    set text(size:14pt,font:if en{latin-serif}else{face},top-edge:1em,bottom-edge:0pt)
    set par(leading:7pt,spacing:7pt)
    content
    if keys.len()>0{v(10pt);[#text(if en{"Keywords: "}else{"关键词："},font:f,size:14pt,weight:"bold")#keys.join(if en{"; "}else{"；"})]}
  }
  set page(..spec,header:none,footer:none,numbering:none)
  if "abstract" in slots{abstract(meta.title,slots.abstract,meta.keywords_list)}
  if "abstract-en" in slots{abstract(g("title_en"),slots.at("abstract-en"),meta.keywords_en_list,en:true)}
  let body=nodes(slots.body)
  if body.any(is-chapter){
    show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
      #text(it.body(),font:if it.level==1{sans}else{face},size:12pt)
      #h(.25em)#box(width:1fr,repeat([…]))#h(.25em)#context folio(it.element.location())
    ]))
    sec([目　录],outline(title:none,depth:3,indent:1em),list:false)
  }
  new();set page(..spec,header:header,header-ascent:6mm,footer:none,numbering:none)
  counter(heading).update(0)
  set figure.caption(separator:h(1em))
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):f=>{
    show table:t=>{
      let h=t.children.at(0,default:none)
      if h!=none and h.func()==table.header and f.numbering!=none and not t.children.any(x=>x.func()==table.hline){
        let n=h.children.len()
        let more=context if here().page()>f.location().page(){
          block(inset:(bottom:5pt),align(right,[续表 #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))]))
        }
        table(columns:t.columns,table.header(table.cell(colspan:n,inset:0pt,more),table.hline(stroke:1.5pt),
          ..h.children,table.hline(stroke:1pt)),..t.children.slice(1),table.hline(stroke:1.5pt))
      }else{t}
    }
    f
  }
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:3pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt)
  set math.equation(supplement:[公式],number-align:right)
  show math.equation:set par(leading:0pt)
  let phon=counter(footnote)
  let foot-num(n,p)=context{
    let notes=query(footnote).filter(x=>x.location().page()==p)
    let base=if notes.len()>0{phon.at(notes.first().location()).at(0,default:n)}else{n}
    str(calc.max(1,n - base + 1))
  }
  set footnote(numbering:n=>context foot-num(n,here().page()))
  set footnote.entry(indent:0pt)
  show footnote.entry:it=>context{
    let l=it.note.location()
    block(breakable:false,[#link(l,foot-num(phon.at(l).first(),l.page()))#h(1em)#it.note.body])
  }
  show footnote.entry:set text(font:face,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt)
  let restart()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  let spread(items,app:false)={
    let k=0
    if app and not items.any(is-chapter){new();restart();k=1;heading([附录 1],numbering:none)}
    for x in items{
      if is-chapter(x){
        if app or k>0{new-chapter()}
        restart()
        if app{
          k+=1
          let h=heading([附录 #numbering("1",k)　#x.body],numbering:none)
          let a=x.at("label",default:none)
          if a==none{h}else{[#h#a]}
        }else if x.body in ([结论],[结论与展望],[结论与建议],[总结与展望]){
          let h=heading(x.body,numbering:none)
          let a=x.at("label",default:none)
          if a==none{h}else{[#h#a]}
        }else{k+=1;x}
      }else if x.func()==heading and x.depth>3{
        let label=x.at("label",default:none)
        let h=block(sticky:true,text(x.body,font:sans,size:12pt,weight:"bold"))
        if label==none{h}else{[#h#label]}
      }else{
        let j=calc.max(1,k)
        set figure(numbering:n=>numbering(if app{"1-1"}else{"1.1"},j,n))
        set math.equation(numbering:n=>[(#numbering(if app{"1-1"}else{"1.1"},j,n))])
        x
      }
    }
  }

  spread(body)
  if slots.bibliography!=none and slots.bibliography!=[]{sec([参考文献],render-bib(slots.bibliography,size:12pt,leading:6pt,entry-spacing:6pt))}
  if not blind and "acknowledgements" in slots{sec([致谢],slots.acknowledgements)}
  if "appendix" in slots{
    let xs=nodes(slots.appendix)
    let first=xs.position(is-chapter)
    if first==none{spread(xs,app:true)}
    else{
      let intro=xs.slice(0,first)
      if intro.len()>0 and repr(intro.last().func())=="context"{intro.pop()}
      spread((xs.at(first),)+intro+xs.slice(first+1),app:true)
    }
  }
}
