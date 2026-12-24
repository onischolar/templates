#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let p(k)=if blind{""}else{g(k)}
  let au=if blind{()}else{meta.authors.map(a=>a.name)}
  let face=latin-serif+zh-serif
  let sans=latin-serif.slice(0,-2)+zh-sans
  let spec=(paper:"a4",margin:(top:26mm,bottom:25mm,left:32mm,right:26mm))
  let new()=pagebreak(weak:true)
  let new-chapter()=new()
  let nodes(x)=if x.func()==[].func(){x.children}else{(x,)}
  let is-chapter(x)=x.func()==heading and x.depth==1
  let clean(c)=page(..spec,header:none,footer:none,numbering:none,c)
  let cen(c,n:12pt,f:face,w:"regular")=align(center,{
    set par(first-line-indent:0pt,leading:6pt,spacing:0pt,justify:false)
    text([#c],font:f,size:n,weight:w)
  })
  let fields=(("论文作者姓名",au.join("、")),("作 者 学 号",p("student_id")),("所 在 学 院",[物理与电子学院]),
    ("所 学 专 业",p("major")),("导师姓名职称",(p("advisor"),p("advisor_title")).join("　")),("论文完成时间",p("completed")))
  show:oni-academic-defaults
  set document(title:meta.title,author:au)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),spacing:0pt,leading:6pt,justify:true)
  clean({
    set par(first-line-indent:0pt,justify:false)
    if p("student_id") != ""{text([编号：#p("student_id")],font:sans,size:10.5pt)}
    v(31mm)
    cen([河南大学 #g("year") 届本科毕业论文],n:24pt,f:sans,w:"bold")
    v(25mm);cen(meta.title,n:15pt,f:sans,w:"bold")
    v(36mm);block(inset:(x:13mm),grid(columns:(39mm,1fr),row-gutter:13pt,align:bottom,
      ..fields.map(((k,v))=>(text([#k：],font:sans,size:15pt),block(width:100%,stroke:(bottom:.5pt),inset:(bottom:2pt),cen(v,n:15pt,f:sans)))).flatten()))
  })
  if not blind{
    if g("promise_pdf")!=""{oni-embed-pdf-pages(g("promise_pdf"),pages:(1,))}
    else if g("archive")==true{clean({
      cen([河南大学本科生毕业论文（设计、创作）承诺书],n:18pt,f:sans,w:"bold");v(15mm)
      let info=((([论文（设计、创作）题目],meta.title),),(([学生姓名],au.join("、")),([所学专业],p("major"))),
        (([学号],p("student_id")),([完成时间],(p("started"),p("completed")).filter(v=>v!="").join(" — "))),(([指导教师姓名],p("advisor")),([职称],p("advisor_title"))))
      for row in info{grid(columns:if row.len()==1{(46mm,1fr)}else{(31mm,1fr,27mm,1fr)},
        column-gutter:4pt,row-gutter:9pt,..row.map(((k,v))=>(k,block(width:100%,stroke:(bottom:.5pt),cen(v)))).flatten());v(12pt)}
      v(12mm);[承诺内容：];parbreak()
      [1、本毕业论文（设计、创作）是学生#au.join("、")在导师#p("advisor")的指导下独立完成的，没有抄袭、剽窃他人成果，没有请人代做，若在毕业论文（设计、创作）的各种检查、评比中被发现有以上行为，愿按学校有关规定接受处理，并承担相应的法律责任。]
      parbreak();[2、学校有权保留并向上级有关部门送交本毕业论文（设计、创作）的复印件和磁盘。]
      v(18pt);[备注：#g("remarks")];v(24mm)
      grid(columns:(1fr,1fr),[学生签名：],[指导教师签名：],[年　月　日],[年　月　日])
      v(12mm);text([说明：学生毕业论文（设计、创作）如有保密等要求，请在备注中明确，承诺内容第2条即以备注为准。],size:10.5pt)
    })}
    if g("records_pdf")!=""{oni-embed-pdf-pages(g("records_pdf"),pages:range(1,meta.at("records_count",default:1)+1))}
  }
  let num(..q)=if q.pos().len()==1{[第 #numbering("1",q.pos().first()) 章　]}else{numbering("1.1",..q.pos())}
  set heading(numbering:num)
  show heading:it=>{
    let l=it.level;let n=(18pt,15pt,14pt,12pt).at(l - 1,default:12pt)
    set text(font:if it.body==[Abstract]{latin-serif}else{sans},size:n,weight:"bold")
    set par(first-line-indent:0pt,leading:4pt,justify:false)
    align(if l==1{center}else{left},block(above:n/2,below:n/2,sticky:true,it))
  }
  let header={cen([河南大学学士学位论文],n:9pt);v(2pt)
    line(length:100%,stroke:.8mm);v(1mm);line(length:100%,stroke:.4pt)}
  let foot(pat)=context cen(counter(page).display(pat),n:10.5pt,f:latin-serif)
  let sec(t,c,list:true)={new();heading(t,numbering:none,outlined:list);c}
  let kw(k,x,f,sep)=if x.len()>0{v(18pt);block({
    set par(first-line-indent:0pt);[#text(k,font:f,size:12pt,weight:"bold")#x.join(sep)]
  })}
  set page(..spec,header:header,header-ascent:6mm,footer:foot("I"),footer-descent:6mm,numbering:none)
  set par(first-line-indent:(amount:2em,all:true),spacing:6pt,leading:6pt,justify:true)
  counter(page).update(1)
  if "abstract" in slots{
    sec([摘　要],{v(9pt);slots.abstract;kw("关键词：",meta.keywords_list,sans,"，")})
  }
  if "abstract-en" in slots{
    sec([Abstract],{set text(font:latin-serif,lang:"en")
      v(9pt);slots.at("abstract-en");kw("Keywords: ",meta.keywords_en_list.map(lower),latin-serif,", ")
    })
  }
  let body=nodes(slots.body)
  let folio(loc)={
    let m=query(<henu-main>).at(0,default:none)
    numbering(if m!=none and loc.page()>=m.location().page(){"1"}else{"I"},..counter(page).at(loc))
  }
  if body.any(is-chapter){
    show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
      #text(it.body(),font:if it.level==1{sans}else{face},size:12pt)
      #h(.25em)#box(width:1fr,repeat([…]))#h(.25em)#context folio(it.element.location())
    ]))
    sec([目　录],outline(title:none,depth:3,indent:1em))
  }
  new()
  set page(..spec,header:header,header-ascent:6mm,footer:foot("1"),footer-descent:6mm,numbering:none)
  counter(page).update(1);[#metadata(none)<henu-main>];counter(heading).update(0)
  set footnote(numbering:n=>if n < 21{str.from-unicode(0x245f+n)}else{str(n)})
  set figure.caption(separator:h(.5em))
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
          align(right,text([表 #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))（续表）],size:10.5pt))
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
        set figure(numbering:n=>numbering(if app{"A1"}else{"1.1"},j,n))
        set math.equation(numbering:n=>[(#numbering(if app{"A1"}else{"1.1"},j,n))])
        x
      }
    }
  }
  spread(body)
  if slots.bibliography!=none and slots.bibliography!=[]{sec([参考文献],render-bib(slots.bibliography,size:10.5pt,leading:6pt,entry-spacing:0pt))}
  if "appendix" in slots{
    let xs=nodes(slots.appendix)
    let k=xs.position(is-chapter)
    if k==none{spread(xs,app:true)}else{
      let last=xs.slice(0,k).enumerate().filter(((_,x))=>x not in ([],[ ]) and x.func()!=parbreak).map(x=>x.first()).last(default:none)
      let at=if last!=none and xs.at(last).func()==(context []).func(){last}else{k}
      spread(xs.slice(at,k)+(xs.at(k),)+xs.slice(0,at)+xs.slice(k+1),app:true)
    }
  }
  if not blind and "acknowledgements" in slots{sec([致　谢],slots.acknowledgements)}
}
