#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k,d:"")=meta.at(k,default:d)
  let hide=meta.is_blind
  let p(k)=if hide{""}else{g(k)}
  let authors=if hide{()}else{meta.authors.map(a=>a.name)}
  let hz=g("humanities",d:false)
  let serif=latin-serif+zh-serif
  let hei=latin-serif.slice(0,-2)+zh-sans
  let kai=zh-kai
  let a4=(paper:"a4",margin:(top:20mm,bottom:20mm,left:25mm,right:20mm))
  let new()=pagebreak(weak:true)
  let view(x)=page(..a4,header:none,footer:none,numbering:none,x)
  let centerline(s,n:12pt,f:hei,w:"bold")=align(center,{
    set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:0pt)
    text([#s],font:f,size:n,weight:w,top-edge:1em,bottom-edge:0pt)
  })
  let field(s,n:12pt)=block(width:100%,stroke:(bottom:.45pt),inset:(bottom:1pt),centerline(s,n:n,f:kai))
  let folio(loc)={
    let first=query(<fjnu-ug-main>).at(0,default:none)
    loc.page() - (if first==none{loc.page()}else{first.location().page()}) + 1
  }
  let foot=context{
    [#metadata(none)<fjnu-ug-main>]
    centerline(folio(here()),n:10.5pt,f:latin-serif,w:"regular")
  }
  let chapter(x)=x.func()==heading and x.depth==1
  let nodes(x)=if x.func()==[].func(){x.children}else{(x,)}
  let body=nodes(slots.body)
  let num(..q)={
    let r=q.pos()
    if r.len()==0{[]}else if not hz{numbering("1.1",..r)}
    else{
      let i=r.last()
      if r.len()==1{numbering("一、",i)}
      else if r.len()==2{numbering("（一）",i)}
      else if r.len()==3{numbering("1.",i)}
      else{numbering("（1）",i)}
    }
  }
  show:oni-academic-defaults
  set document(title:meta.title,author:authors)
  set text(font:serif,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),spacing:0pt,leading:1.5pt,justify:true)
  if not hide{view({
    v(13mm);align(center,image("logo.png",width:32mm));v(3mm)
    align(center,image("school.png",width:82.7mm));v(15mm)
    centerline([福建师范大学],n:18pt)
    centerline(if g("year")==""{[本科毕业论文]}else{[#g("year") 届本科毕业论文]},n:17pt)
    v(24mm)
    let fields=(("学　　院",p("college")),("专　　业",p("major")),("学　　号",p("student_id")),
      ("姓　　名",authors.join("、")),("指导老师",p("advisor")))
    block(inset:(x:35mm),grid(columns:(26mm,1fr),row-gutter:6pt,align:bottom,
      ..fields.map(((k,s))=>(text(k,font:kai,size:12pt,weight:"bold"),field(s))).flatten()))
  })}
  set page(..a4,header:none,footer:foot,footer-descent:5mm,numbering:none)
  set par(first-line-indent:(amount:2em,all:true),spacing:1.5pt,leading:1.5pt,justify:true)
  set heading(numbering:num)
  show heading:it=>{
    let l=it.level;let named=it.numbering!=none
    set text(font:if hz and l==4{serif}else{hei},size:if named{(14pt,12pt,10.5pt,10.5pt).at(l - 1,default:10.5pt)}else{10.5pt},
      weight:if hz and l==4{"regular"}else{"bold"})
    set par(first-line-indent:0pt,justify:false,leading:2pt)
    if not hz and l>3{block(sticky:true,inset:(left:2em),it.body)}
    else{block(inset:(left:if named and hz{2em}else{0pt}),above:if l==1{10.5pt}else{5.25pt},
      below:if l==1{5.25pt}else{0pt},sticky:true,it)}
  }
  let identities(en:false)=if not hide{
    let org=if en{(p("college_en"),p("major_en"))}else{(p("college"),p("major"))}
    let author=if en{p("name_en")}else{authors.join("、")}
    let advisor=if en{p("advisor_en")}else{p("advisor")}
    let details=(p("student_id"),author,if advisor==""{""}else if en{[Advisor: #advisor]}else{[指导教师 #advisor]})
    let values(xs)=xs.filter(x=>x!="")
    let report(xs)=if values(xs).len()>0{centerline(values(xs).map(x=>[#x]).join([　]),n:12pt,f:if en{latin-serif}else{kai})}
    report(org);report(details)
  }
  let abstract(label,c,keys,en:false)={
    v(10.5pt)
    let f=if en{latin-serif}else{kai}
    let n=if en{10.5pt}else{9pt}
    set text(font:f,size:n,weight:"bold",top-edge:1em,bottom-edge:0pt)
    set par(leading:2pt)
    [#text(label,font:if en{f}else{hei}) #c]
    if keys.len()>0{parbreak();[#text(if en{[【Keywords】]}else{[【关键词】]},font:if en{f}else{hei}) #keys.join(if en{"; "}else{"；"})]}
  }
  centerline(meta.title,n:18pt)
  if g("subtitle")!=""{centerline(g("subtitle"),n:14pt)}
  v(10.5pt);identities()
  if "abstract" in slots{abstract([【摘 要】],slots.abstract,meta.keywords_list)}
  if body.any(chapter) and not g("omit_toc",d:false){
    new()
    centerline([目　录],n:10.5pt)
    show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
      #text(it.body(),font:if it.level==1{hei}else{serif},size:10.5pt)
      #h(.25em)#box(width:1fr,repeat([…]))#h(.25em)#context folio(it.element.location())
    ]))
    outline(title:none,depth:if hz{4}else{3},indent:1em)
    new()
  }
  set figure.caption(separator:h(.6em))
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.caption:set align(center)
  show figure.caption:set text(font:serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:0pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):f=>{
    show table:t=>{
      let h=t.children.at(0,default:none)
      if h!=none and h.func()==table.header and f.numbering!=none and not t.children.any(x=>x.func()==table.hline){
        let n=h.children.len()
        let more=context if here().page()>f.location().page(){block(width:100%,inset:(bottom:5pt),align(right,[续表 #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))]))}
        table(columns:t.columns,table.header(table.cell(colspan:n,inset:0pt,more),table.hline(stroke:1.5pt),
          ..h.children,table.hline(stroke:1pt)),..t.children.slice(1),table.hline(stroke:1.5pt))
      }else{t}
    }
    f
  }
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:3pt))
  show table:set text(font:serif,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:0pt)
  set math.equation(supplement:[式],number-align:right)
  show math.equation:set par(leading:0pt)
  set footnote(numbering:n=>if n < 21{str.from-unicode(0x245f+n)}else{str(n)})
  show footnote.entry:set text(font:serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt)
  let text-part(items,app:false)={
    let k=0
    let first=items.position(chapter)
    let preface=app and first!=none and first>0
    if app and not items.any(chapter){new();k=1;heading([附录 1],numbering:none)}
    if preface{new();heading([附录 1],numbering:none)}
    for it in items{
      if chapter(it){
        k+=1
        counter(math.equation).update(0)
        if app{
          if not (preface and k==1){new()}
          let h=if preface and k==1{heading(it.body,level:2,numbering:none)}else{heading([附录 #k　#it.body],numbering:none)}
          let a=it.at("label",default:none)
          if a==none{h}else{[#h#a]}
        }else{it}
      }else{
        let j=calc.max(1,k)
        set math.equation(numbering:n=>[(#(j)-#n)])
        it
      }
    }
  }
  text-part(body)
  if "appendix" in slots{text-part(nodes(slots.appendix),app:true)}
  if slots.bibliography!=none and slots.bibliography!=[]{
    v(21pt);heading([参考文献],numbering:none)
    render-bib(slots.bibliography,size:10.5pt,leading:2pt,entry-spacing:0pt)
  }
  if not hide and "acknowledgements" in slots{heading([致谢],numbering:none);slots.acknowledgements}
  if "abstract-en" in slots{
    new()
    if g("title_en")!=""{centerline(g("title_en"),n:18pt,f:latin-serif)}
    v(10.5pt);identities(en:true)
    abstract([【Abstract】],slots.at("abstract-en"),meta.keywords_en_list,en:true)
  }
  if not hide{
    if g("signed_pdf")!=""{oni-embed-pdf-pages(g("signed_pdf"),pages:(1,))}
    else{view({set par(spacing:0pt);
      centerline([诚信承诺书],n:18pt);v(22pt)
      set text(size:12pt,top-edge:1em);set par(leading:7pt)
      [本人（姓名）#authors.join("、")　学号 #p("student_id")　专业 #p("major")　郑重承诺：]
      parbreak();[1. 所呈交的毕业论文（设计）（题目：#meta.title）是在指导教师指导下自主完成，毕业论文（设计）选题和研究内容中不存在不正当引用、抄袭、伪造、篡改、代写、买卖等行为。]
      parbreak();[2. 在毕业论文（设计）撰写过程中使用了AI工具，名称：#g("ai_tool")；版本：#g("ai_version")；使用部分：#g("ai_parts")。使用AI工具中，本人严格遵守《福建师范大学本科毕业论文（设计）AI工具使用规定（试行）》，不存在学术不端行为。]
      parbreak();[3. 本人完全理解上述承诺内容，自愿签署本承诺书，如有违反以上行为，愿意承担一切责任。]
      v(33pt);align(right,[承诺人（签名）：#h(20mm)]);v(18pt);align(right,[年　　月　　日])
    })}
  }
}
