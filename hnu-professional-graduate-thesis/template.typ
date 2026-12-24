#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let margin=(x:30mm,y:25mm)
  let sheet=(paper:"a4",margin:margin)
  let face=latin-serif+zh-serif
  let anonymous=meta.is_blind
  let degree="硕士"
  let doctor=degree+"学位论文"
  let g(k)=meta.at(k,default:"")
  let p(k)=if anonymous{""}else{g(k)}
  let names=if anonymous{()}else{meta.authors.map(x=>x.name)}
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let root(x)=x.func()==heading and x.depth==1
  let chapter(..xs)=if xs.pos().len()==1{[第 #xs.pos().first() 章]}else if xs.pos().len()==4{[(#xs.pos().last())]}else{numbering("1.1",..xs.pos())}
  let cen(c,n:12pt,font:face,w:"regular")=align(center,{
    set par(first-line-indent:0pt,spacing:0pt,leading:5pt,justify:false)
    text(c,size:n,font:font,weight:w)
  })
  let fmt(loc)={
    let start=query(<hnu-body>).at(0,default:none)
    if start!=none and loc.page()>=start.location().page(){"1"}else{"I"}
  }
  let display(loc)={
    let n=counter(page).at(loc).first()
    let pattern=fmt(loc)
    let anchor=if pattern=="1"{<hnu-body>}else{<hnu-front>}
    let start=query(anchor).at(0,default:none)
    let skipped=if start!=none{query(<hnu-before-recto>).filter(x=>{
      let i=x.location().page()
      i>=start.location().page() and i + 1 < loc.page() and calc.odd(i)
    }).map(x=>x.location().page()).dedup().len()}else{0}
    numbering(pattern,calc.max(1,n - skipped))
  }
  let is-verso(loc)=calc.even(loc.page()) and query(<hnu-before-recto>).any(
    x=>x.location().page()+1==loc.page())
  let header=context if not is-verso(here()){
    let h=if calc.odd(here().page()){("湖南大学"+doctor)}else{meta.title}
    stack(dir:ttb,spacing:1pt,block(width:100%,cen(h,n:9pt)),
      line(length:100%,stroke:1.1pt),line(length:100%,stroke:.4pt))
  }
  let folio=context if not is-verso(here()){cen(display(here()),n:9pt,font:latin-serif)}

  show: oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(size:12pt,font:face,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  let leaf(c)=page(..sheet,header:none,footer:none,numbering:none,c)
  let back()=leaf(box(width:0pt,height:0pt))
  let fields(data,ruled:false,gap:8pt)={
    let rows=data.filter(x=>x.last()!="")
    if rows.len()>0{
      set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
      align(center,block(width:125mm,grid(columns:(44mm,1fr),column-gutter:7pt,row-gutter:gap,
        ..rows.map(((k,v))=>(text(k,font:zh-sans),block(width:100%,stroke:if ruled{(bottom:.45pt)}else{none},[#v]))).flatten())))
    }
  }
  let common=(("作者姓名：",names.join("、")),("指导老师：",p("advisor")),("",p("coadvisor")),
    ("培养单位：",p("department")),("专业类别：",g("major")),("专业领域：",g("field")))
  leaf({
    v(25mm);align(center,image("wordmark.png",height:30mm))
    v(14mm);cen(doctor,n:22pt,font:zh-sans)
    v(1fr);cen(meta.title,n:26pt,font:zh-sans)
    v(1fr);fields(common);v(16mm)
  });back()
  {
    leaf({
      fields((("学校代码","10532"),("学号",p("student_id")),("密级",g("secret"))),ruled:true)
      v(1fr);cen([湖南大学#doctor],n:18pt)
      v(1fr);cen(meta.title,n:22pt,font:zh-sans)
      v(1fr);fields(common+(("论文提交日期：",p("submit")),("论文答辩日期：",p("defend")),
        ("答辩委员会主席：",p("chair"))),ruled:true);v(16mm)
    });back()
    leaf({
      v(14mm);cen(g("title_en"),n:15pt,font:latin-serif)
      v(1fr)
      let lines=([by],p("student_en"),p("undergraduate_en"),[A thesis submitted in partial satisfaction of the],
        [requirements for the degree of],g("degree_en"),[in],g("field_en"),[in the],[Graduate School],[of],
        [Hunan University],[Supervisor],p("advisor_en"),p("coadvisor_en"),g("date_en")).filter(x=>x!="")
      stack(dir:ttb,spacing:16pt,..lines.map(x=>cen([#x],font:latin-serif)))
      v(1fr)
    });back()
    if not anonymous and g("statement_pdf")!=""{oni-embed-pdf-pages(g("statement_pdf"),pages:(1,))}
    else{leaf({
      cen([湖　南　大　学],n:18pt,font:zh-sans);v(7pt)
      cen([学位论文原创性声明],n:18pt,font:zh-sans);v(14pt)
      [本人郑重声明：所呈交的论文是本人在导师的指导下独立进行研究所取得的研究成果。除了文中特别加以标注引用的内容外，本论文不包含任何其他个人或集体已经发表或撰写的成果作品。对本文的研究做出重要贡献的个人和集体，均已在文中以明确方式标明。本人完全意识到本声明的法律后果由本人承担。]
      v(25pt);[作者签名：　　　　　　　　　日期：　　　　年　　月　　日]
      v(1fr);cen([学位论文版权使用授权书],n:18pt,font:zh-sans);v(14pt)
      [本学位论文作者完全了解学校有关保留、使用学位论文的规定，同意学校保留并向国家有关部门或机构送交论文的复印件和电子版，允许论文被查阅和借阅。本人授权湖南大学可以将本学位论文的全部或部分内容编入有关数据库进行检索，可以采用影印、缩印或扫描等复制手段保存和汇编本学位论文。]
      [涉密学位论文在解密后适用本授权书。]
      v(25pt);[作者签名：　　　　　　　　　日期：　　　　年　　月　　日]
      [导师签名：　　　　　　　　　日期：　　　　年　　月　　日]
      v(1fr)
    })}
    back()
  }
  set heading(numbering:chapter)
  show heading: it=>{
    let l=it.level
    set text(font:zh-sans,weight:"bold",size:(18pt,15pt,14pt,12pt).at(l - 1,default:12pt))
    set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
    align(if l==1{center}else{left},block(above:(10pt,12pt,6pt,6pt).at(l - 1,default:6pt),below:(30pt,12pt,6pt,6pt).at(l - 1,default:6pt),sticky:true,it))
  }
  let recto()={
    [#metadata(none)<hnu-before-recto>]
    pagebreak(weak:true,to:"odd")
  }
  let new()=pagebreak(weak:true)
  let title(t,c,listed:true,on-recto:false)={
    if on-recto{recto()}else{new()}
    heading(t,numbering:none,outlined:listed);c
  }
  let kw(tag,x,sep,font:zh-sans)=if x.len()>0{
    v(18pt)
    block({
      set par(first-line-indent:0pt)
      text(tag,size:14pt,font:font,weight:"bold")
      text(x.join(sep),size:12pt,font:font,weight:"bold")
    })
  }
  set page(..sheet,header:header,header-ascent:14.5mm,footer:folio,footer-descent:11.8mm,numbering:none)
  counter(page).update(1)
  [#metadata(none)<hnu-front>]
  if "abstract" in slots{
    new()
    heading([摘　要],numbering:none);v(8pt);slots.abstract
    kw([关键词：],meta.keywords_list,"；")
  }
  if "abstract-en" in slots{
    if "abstract" in slots{recto()}else{new()}
    show heading:set text(font:latin-serif)
    heading([Abstract],numbering:none);v(8pt)
    set text(font:latin-serif,lang:"en")
    slots.at("abstract-en");kw([Key words: ],meta.keywords_en_list,"; ",font:latin-serif)
  }
  let body=nodes(slots.body)
  if body.any(root){
    show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
      #text(it.body(),font:if it.level==1{latin-serif.slice(0, -2) + zh-sans}else{face})
      #h(.3em)#box(width:1fr,it.fill)#h(.3em)#context display(it.element.location())
    ]))
    title([目　录],outline(title:none,depth:4,indent:2em),listed:false,on-recto:"abstract" in slots or "abstract-en" in slots)
  }
  context {
    let pics=figure.where(kind:image)
    let tbls=figure.where(kind:table)
    if query(pics).len()>0{
      title([插图索引],outline(title:none,target:pics))
    }
    if query(tbls).len()>0{
      title([附表索引],outline(title:none,target:tbls))
    }
  }
  if "symbols" in slots{title([符号和缩略语说明],slots.symbols)}
  recto();counter(page).update(1);[#metadata(none)<hnu-body>]
  counter(heading).update(0)
  set figure.caption(separator:h(1em))
  set footnote.entry(separator:line(length:25%,stroke:.5pt))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table): f=>{
    show figure.caption:set text(font:latin-serif.slice(0, -2) + zh-sans)
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        table(columns:(1fr,)*h.children.len(),
          table.header(table.hline(stroke:1.5pt),..h.children,table.hline(stroke:.75pt)),
          ..it.children.slice(1),table.hline(stroke:1.5pt))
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
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,justify:true)
  let reset()={
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
  }
  let series(items,appendix:false)={
    let n=0
    for x in items{
      if root(x){
        new();reset();n+=1
        if appendix{
          let h=heading([附录 #numbering("A",n)　#x.body],numbering:none)
          let tag=x.at("label",default:none)
          if tag==none{h}else{[#h#tag]}
          counter(heading).update((n,0))
        }else{x}
      }else{
        let i=calc.max(1,n)
        let f=if appendix{"A.1"}else{"1.1"}
        set heading(numbering:if appendix{(..xs)=>numbering("A.1",..xs.pos())}else{chapter})
        set figure(numbering:k=>numbering(f,i,k))
        set math.equation(numbering:k=>[(#numbering(f,i,k))])
        x
      }
    }
  }
  series(body)
  if slots.bibliography!=none and slots.bibliography!=[]{
    title([参考文献],render-bib(slots.bibliography,size:12pt,leading:11pt,entry-spacing:0pt))
  }
  if "appendix" in slots{
    recto()
    let xs=nodes(slots.appendix)
    let k=xs.position(root)
    if k==none{title([附　录],[]);reset();series(xs,appendix:true)}else{
      let last=xs.slice(0,k).enumerate().filter(((_,x))=>x not in ([],[ ]) and x.func()!=parbreak).map(x=>x.first()).last(default:none)
      let at=if last!=none and xs.at(last).func()==(context []).func(){last}else{k}
      series(xs.slice(at,k)+(xs.at(k),)+xs.slice(0,at)+xs.slice(k+1),appendix:true)
    }
  }
  if "detailed-zh-abstract" in slots{
    title([详细中文摘要],{
      cen(g("title_zh"),n:15pt,font:zh-sans,w:"bold")
      slots.at("detailed-zh-abstract")
    },on-recto:true)
  }
  if not anonymous and "publications" in slots{title([攻读学位期间的学术成果],slots.publications,on-recto:true)}
  if not anonymous and "acknowledgements" in slots{title([致　谢],slots.acknowledgements,on-recto:true)}
  if not anonymous and "defense-committee" in slots{title([答辩委员会名单],slots.at("defense-committee"),on-recto:true)}
}
