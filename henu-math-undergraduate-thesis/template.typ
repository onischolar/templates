#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let p(k)=if blind{""}else{g(k)}
  let au=if blind{()}else{meta.authors.map(a=>a.name)}
  let face=latin-serif+zh-serif
  let sans=latin-serif.slice(0,-2)+zh-sans
  let spec=(paper:"a4",margin:(top:28mm,bottom:22mm,x:25mm))
  let new()=pagebreak(weak:true)
  let new-chapter()=new()
  let nodes(x)=if x.func()==[].func(){x.children}else{(x,)}
  let is-chapter(x)=x.func()==heading and {let lv=x.fields().at("level",default:auto);if lv==auto{x.fields().at("depth",default:1)==1}else{lv==1}}
  let clean(c)=page(..spec,header:none,footer:none,numbering:none,c)
  let cen(c,n:12pt,f:face,w:"regular")=align(center,{
    set par(first-line-indent:0pt,leading:6pt,spacing:0pt,justify:false)
    text([#c],font:f,size:n,weight:w)
  })
  let fields=(("论文作者姓名",au.join("、")),("作 者 学 号",p("student_id")),("所 在 学 院",[数学与统计学院]),
    ("所 学 专 业",p("major")),("导 师 姓 名",p("advisor")),("导 师 职 称",p("advisor_title")))
  show:oni-academic-defaults
  set document(title:meta.title,author:au)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),spacing:0pt,leading:6pt,justify:true)
  clean({
    set par(first-line-indent:0pt,justify:false)
    v(24mm)
    cen([河南大学 #g("year") 届本科毕业论文],n:18pt,f:sans,w:"bold")
    v(25mm);cen(meta.title,n:22pt,f:sans,w:"bold")
    v(30mm);block(inset:(x:13mm),grid(columns:(39mm,1fr),row-gutter:13pt,align:bottom,
      ..fields.map(((k,v))=>(text([#k：],font:sans,size:16pt),block(width:100%,stroke:(bottom:.5pt),inset:(bottom:2pt),cen(v,n:16pt,f:sans)))).flatten()));v(16mm);cen(p("completed"),n:16pt,f:sans)
  })
  if g("print_duplex")==true{clean([])}
  let num(..q)=if q.pos().len()==1{[第 #numbering("1",q.pos().first()) 章　]}else{numbering("1.1",..q.pos())}
  set heading(numbering:num)
  show heading:it=>{
    let l=it.level;let n=(16pt,15pt,14pt,12pt).at(l - 1,default:12pt)
    set text(font:if it.body==[Abstract]{latin-serif}else{sans},size:n,weight:"bold")
    set par(first-line-indent:0pt,leading:4pt,justify:false)
    align(if l==1{center}else{left},block(above:if l==1{18pt}else{9pt},below:if l==1{18pt}else{9pt},sticky:true,it))
  }
  let header={cen([河南大学本科毕业论文],n:9pt);v(2pt);line(length:100%,stroke:.4pt)}
  let foot(pat)=context cen(counter(page).display(pat),n:10.5pt,f:latin-serif)
  let sec(t,c,list:true)={new();heading(t,numbering:none,outlined:list);c}
  let kw(k,x,f,sep)=if x.len()>0{v(18pt);block({
    set par(first-line-indent:2em);[#text(k,font:f,size:14pt,weight:"bold")#x.join(sep)]
  })}
  set page(..spec,header:none,footer:none,numbering:none)
  set par(first-line-indent:(amount:2em,all:true),spacing:6pt,leading:6pt,justify:true)
  counter(page).update(1)
  if "abstract" in slots{
    sec([摘  要],{v(9pt);slots.abstract;kw("关键词：",meta.keywords_list,sans,"；")},list:false)
  }
  if "abstract-en" in slots{
    sec([Abstract],{set text(font:latin-serif,lang:"en")
      v(9pt);slots.at("abstract-en");kw("Keywords: ",meta.keywords_en_list,latin-serif,"; ")
    },list:false)
  }
  let body=nodes(slots.body)
  if body.any(is-chapter){
    show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
      #text(it.body(),font:if it.level==1{sans}else{face},size:12pt)
      #h(.25em)#box(width:1fr,repeat([…]))#h(.25em)#context counter(page).at(it.element.location()).first()
    ]))
    sec([目  录],outline(title:none,depth:3,indent:1em),list:false)
  }
  new()
  set page(..spec,header:header,header-ascent:6mm,footer:foot("1"),footer-descent:6mm,numbering:none)
  counter(page).update(1);counter(heading).update(0)
  set footnote(numbering:n=>if n < 21{str.from-unicode(0x245f+n)}else{str(n)})
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:sans,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  // 原规范要求能在一页放下的表不分页；超整页的输入保留原数据并自然续排。
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.where(kind:table):f=>context{
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        table(columns:it.columns,align:it.align,table.header(table.hline(stroke:1.5pt),..h.children,table.hline(stroke:1pt)),..it.children.slice(1),table.hline(stroke:1.5pt))
      }else{it}
    }
    let tall=measure(f.body,width:453.54pt).height + 32pt > 700pt
    block(breakable:tall,f)
  }
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:4pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  set math.equation(supplement:[式],number-align:right)
  show math.equation:set par(leading:0pt)
  show footnote.entry:set text(font:face,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt)
  let restart()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  let spread(items,app:false)={
    let k=0
    if app and not items.any(is-chapter){new();restart();k=1;heading([附录 A],numbering:none)}
    let first=if app{items.position(is-chapter)}else{none}
    for (idx,x) in items.enumerate(){
      if first!=none and idx < first{continue}
      if is-chapter(x){
        new-chapter();restart()
        if app{
          k+=1
          let prefix=if idx==first{items.slice(0,idx)}else{()}

          let h=heading([附录 #numbering("A",k)　#x.body],numbering:none)
          let a=x.at("label",default:none)
          if a==none{h}else{[#h#a]}
          {set figure(numbering:n=>numbering("A1",k,n));set math.equation(numbering:n=>[(#numbering("A1",k,n))]);prefix.join()}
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
        set figure(numbering:n=>numbering(if app{"A1"}else{"1.1"},j,n))
        set math.equation(numbering:n=>[(#numbering(if app{"A1"}else{"1.1"},j,n))])
        x
      }
    }
  }
  spread(body)
  if slots.bibliography!=none and slots.bibliography!=[]{sec([参考文献],render-bib(slots.bibliography,size:10.5pt,leading:6pt,entry-spacing:0pt))}
  if "appendix" in slots{spread(nodes(slots.appendix),app:true)}
  if not blind and "acknowledgements" in slots{sec([致谢],slots.acknowledgements)}
}
