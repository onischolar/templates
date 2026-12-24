#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let p(k)=if blind{""}else{g(k)}
  let au=if blind{()}else{meta.authors.map(a=>a.name)}
  let face=latin-serif+zh-serif
  let sans=latin-serif.slice(0,-2)+zh-sans
  let spec=(paper:"a4",margin:(y:30mm,x:25mm))
  let new()=pagebreak(weak:true)
  let new-chapter()=new()
  let nodes(x)=if x.func()==[].func(){x.children}else{(x,)}
  let is-chapter(x)=x.func()==heading and x.depth==1
  let clean(c)=page(..spec,header:none,footer:none,numbering:none,c)
  let cen(c,n:12pt,f:face,w:"regular")=align(center,{
    set par(first-line-indent:0pt,leading:6pt,spacing:0pt,justify:false)
    text([#c],font:f,size:n,weight:w)
  })
  let fields=(("学　　院",p("college")),("专　　业",p("major")),("学　　号",p("student_id")),
    ("指导教师",p("advisor")),("完成时间",p("completed")))
  show:oni-academic-defaults
  set document(title:meta.title,author:au)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),spacing:0pt,leading:6pt,justify:true)
  clean({
    v(11mm);align(center,image("wordmark.png",width:82mm));v(10mm)
    cen(if g("design")==true{[本 科 毕 业 设 计]}else{[本 科 毕 业 论 文]},n:26pt,f:sans,w:"bold")
    v(27mm);cen(meta.title,n:22pt,f:sans,w:"bold")
    if g("subtitle")!=""{v(4pt);cen([——#g("subtitle")],n:16pt,f:sans,w:"bold")}
    v(10mm);cen(au.join("、"),n:16pt)
    v(14mm);block(inset:(x:22mm),grid(columns:(32mm,1fr),row-gutter:10pt,align:bottom,
      ..fields.map(((k,v))=>(text([#k：],size:16pt),block(width:100%,stroke:(bottom:.5pt),inset:(bottom:2pt),cen(v,n:16pt)))).flatten()))
    v(1fr);cen(p("cover_date"),n:15pt);v(12mm)
  })
  if g("print_duplex")==true{clean([])}
  if not blind and g("ai_statement")!=""{oni-embed-pdf-pages(g("ai_statement"),pages:(1,));if g("print_duplex")==true{clean([])}}
  let num(..q)=if q.pos().len()==1{[第#numbering("一",q.pos().first())章　]}else{numbering("1.1",..q.pos())}
  set heading(numbering:num)
  show heading:it=>{
    let l=it.level;let n=(18pt,16pt,14pt,12pt).at(l - 1,default:12pt)
    set text(font:if it.body==[ABSTRACT]{latin-serif}else{sans},size:n,weight:"bold")
    set par(first-line-indent:0pt,leading:4pt,justify:false)
    align(if l==1{center}else{left},block(above:n/2,below:n/2,sticky:true,it))
  }
  let rule(c)={cen(c,n:10.5pt);v(2pt);line(length:100%,stroke:.5pt)}
  let header=context{
    let c=query(heading.where(level:1)).filter(h=>h.location().page()<=here().page()).at(-1,default:none)
    let a=if calc.even(counter(page).get().first()){[长安大学本科毕业设计（论文）]}
      else if c==none{[]}else if c.numbering==none{c.body}
      else{[#numbering(c.numbering,..counter(heading).at(c.location()))#c.body]}
    rule(a)
  }
  let foot(pat)=context cen(counter(page).display(pat),n:10.5pt,f:latin-serif)
  let sec(t,c,list:true)={new();heading(t,numbering:none,outlined:list);c}
  let kw(k,x,f,sep)=if x.len()>0{v(18pt);block({
    set par(first-line-indent:0pt);[#text(k,font:f,size:14pt,weight:"bold")#x.join(sep)]
  })}
  set page(..spec,header:header,header-ascent:10mm,footer:foot("i"),footer-descent:6mm,numbering:none)
  set par(first-line-indent:(amount:2em,all:true),spacing:6pt,leading:6pt,justify:true)
  counter(page).update(1)
  if "abstract" in slots{
    sec([摘　要],{v(9pt);slots.abstract;kw("关键词：",meta.keywords_list,sans,"，")},list:false)
  }
  if "abstract-en" in slots{
    sec([ABSTRACT],{set text(font:latin-serif,lang:"en")
      v(9pt);slots.at("abstract-en");kw("KEY WORDS: ",meta.keywords_en_list.map(lower),latin-serif,", ")
    },list:false)
  }
  let body=nodes(slots.body)
  if body.any(is-chapter){
    show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
      #text(it.body(),font:face,size:12pt)
      #h(.25em)#box(width:1fr,repeat([…]))#h(.25em)#context counter(page).at(it.element.location()).first()
    ]))
    sec([目　录],outline(title:none,depth:3,indent:1em),list:false)
  }
  new()
  set page(..spec,header:header,header-ascent:10mm,footer:foot("1"),footer-descent:6mm,numbering:none)
  counter(page).update(1);counter(heading).update(0)
  set footnote(numbering:n=>[注 #n])
  set figure.caption(separator:h(.65em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):f=>{
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let n=h.children.len()
        let r=table.cell(colspan:n,inset:0pt,context if here().page()>f.location().page() and f.numbering!=none{block(width:100%,inset:(bottom:5pt),{
          cen([表 #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location())) #f.caption.body（续）],n:10.5pt)
        })})
        table(columns:(1fr,)*n,table.header(r,table.hline(stroke:1.5pt),..h.children,table.hline(stroke:1pt)),..it.children.slice(1),table.hline(stroke:1.5pt))
      }else{it}
    }
    f
  }
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:4pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  set math.equation(supplement:[式],number-align:right)
  show math.equation:set par(leading:0pt)
  show footnote.entry:set text(font:face,size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt)
  let restart()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  let spread(items,app:false)={
    let k=0
    if app and not items.any(is-chapter){new();restart();k=1;heading([附录 A],numbering:none)}
    for x in items{
      if is-chapter(x){
        new-chapter();restart()
        if app{
          k+=1
          let h=heading([附录 #numbering("A",k)　#x.body],numbering:none)
          let a=x.at("label",default:none)
          if a==none{h}else{[#h#a]}
        }else if x.body in ([结论],[结论与展望],[结论与建议],[总结与展望]){
          let h=heading(x.body,numbering:none)
          let a=x.at("label",default:none)
          if a==none{h}else{[#h#a]}
        }else{k+=1;x}
      }else{
        let j=calc.max(1,k)
        set figure(numbering:n=>numbering(if app{"A1"}else{"1-1"},j,n))
        set math.equation(numbering:n=>[(#numbering(if app{"A1"}else{"1-1"},j,n))])
        x
      }
    }
  }
  spread(body)
  if not blind and "acknowledgements" in slots{sec([致　谢],slots.acknowledgements)}
  if slots.bibliography!=none and slots.bibliography!=[]{sec([参考文献],render-bib(slots.bibliography,size:10.5pt,leading:6pt,entry-spacing:0pt))}
  if "appendix" in slots{spread(nodes(slots.appendix),app:true)}
}
