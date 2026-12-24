#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let ns=if blind{()}else{meta.authors.map(a=>a.name)}
  let named(k)=if blind{""}else{g(k)}
  let face=latin-serif+zh-serif
  let sans=zh-sans+latin-sans
  let margin=(inside:25mm,outside:20mm,top:25mm,bottom:20mm)
  let sheet=(paper:"a4",margin:margin,binding:left)
  let c(body,n:15pt,f:sans,w:"bold")=align(center,{
    set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
    text([#body],font:f,size:n,weight:w)
  })
  let cen(body,n:12pt)=c(body,n:n,f:face,w:"regular")
  let new()=pagebreak(weak:true)
  let root(x)=x.func()==heading and {let lv=x.fields().at("level",default:auto);if lv==auto{x.fields().at("depth",default:1)==1}else{lv==1}}
  let nodes(x)=if x.func()==[].func(){x.children}else{(x,)}
  let leaf(c)=page(..sheet,header:none,footer:none,numbering:none,{set par(spacing:0pt);c})
  let chapter(..x)={
    let ys=x.pos()
    if ys.len()==1{[第#numbering("一",ys.first())章]}
    else if ys.len()<=3{numbering("1.1",..ys)}
    else if ys.len()==4{[(#ys.last())]}
    else{[]}
  }
  let phase(loc)={
    let v=query(<nuaa-ug-body>).at(0,default:none)
    if v!=none and loc.page()>=v.location().page(){"1"}else{"i"}
  }
  let blank(pg)=query(<nuaa-before>).zip(query(<nuaa-after>)).any(((a,b))=>a.location().page() < pg and pg < b.location().page())
  let folio=context if not blank(here().page()) {
    let f=phase(here())
    align(if calc.odd(here().page()){right}else{left},
      text(if f=="1"{[-#counter(page).display(f)-]}else{counter(page).display(f)},font:face,size:10.5pt))
  }
  let head=context {
    let hs=query(heading.where(level:1))
    let h=hs.find(x=>x.location().page()==here().page())
    let h=if h==none{hs.filter(x=>x.location().page() < here().page()).at(-1,default:none)}else{h}
    let t=if calc.odd(here().page()){[南京航空航天大学本科毕业设计（论文）]}
      else if h==none{[]}
      else if h.numbering==none{h.body}
      else{[#numbering(h.numbering,..counter(heading).at(h.location())) #h.body]}
    c(t,n:10.5pt,f:face,w:"regular")
  }
  show:oni-academic-defaults
  set document(title:meta.title,author:ns)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  leaf({
    set par(first-line-indent:0pt,justify:false,leading:5pt)
    if not blind{align(right,text([编号　#named("serial")],font:sans,size:15pt,weight:"bold"))}
    v(1fr)
    if not blind{align(center,image("nuaa-lockup.png",width:76.5mm))}
    c([本科毕业设计（论文）],n:26pt);v(1fr)
    c([题目　#meta.title],n:22pt)
    if g("subtitle")!=""{v(8pt);c([——#g("subtitle")],n:22pt)}
    v(1fr)
    let fields=(("学生姓名",ns.join("、")),("学　号",named("student_id")),("学　院",named("school")),
      ("专　业",g("major")),("班　级",named("cohort")),("指导教师",named("advisor")),
      ..(if named("industry_advisor")!=""{(("企业导师",named("industry_advisor")),)}else{()}))
    align(center,grid(columns:(30mm,95mm),row-gutter:6pt,align:left+horizon,
      ..fields.map(((a,b))=>(text(a,size:15pt,font:sans,weight:"bold"),
        block(width:100%,inset:(bottom:3pt),stroke:(bottom:.5pt),c(b,n:15pt)))).flatten()))
    v(1fr);c(g("date"),n:15pt)
  })
  if not blind{
    if g("statement_pdf")!=""{oni-embed-pdf-pages(g("statement_pdf"),pages:(1,))}
    else{leaf({
      c([南京航空航天大学]);c([本科毕业设计（论文）诚信承诺书]);v(10pt)
      [本人郑重声明：所呈交的毕业设计（论文）是本人在导师的指导下独立进行研究所取得的成果。论文核心内容（如研究设计、数据分析、结论等）均为原创，未使用AI进行数据篡改与虚构、规避查重等违规操作。尽我所知，除了文中特别加以标注和致谢的内容外，本设计（论文）不包含任何其他个人或集体已经发表或撰写的成果作品。对本设计（论文）所涉及的研究工作作出贡献的其他个人和集体，均已在文中以明确方式标明。]
      v(8pt);[作者签名：　　　　　　　　　日期：　　　年　月　日]
      v(22pt);c([南京航空航天大学]);c([毕业设计（论文）使用授权书]);v(10pt)
      [本人完全了解南京航空航天大学有关收集、保留和使用本人所送交的毕业设计（论文）的规定，即：本科生在校攻读学位期间毕业设计（论文）工作的知识产权单位属南京航空航天大学。学校有权保留并向国家有关部门或机构送交毕业设计（论文）的复印件和电子版，允许论文被查阅和借阅，可以公布论文的全部或部分内容，可以采用影印、缩印或扫描等复制手段保存、汇编论文。保密的论文在解密后适用本声明。]
      v(8pt);[论文涉密情况：]
      par([#(if g("restricted")==true{"□"}else{"☑"}) 不保密])
      par([#(if g("restricted")==true{"☑"}else{"□"}) 保密，保密期（起讫日期：#g("restricted_term")）])
      v(9pt);[作者签名：　　　　　　　　　导师签名：]
      par([日期：　　　年　月　日　　　日期：　　　年　月　日])
    })}
  }
  set heading(numbering:chapter)
  show heading: it=>{
    let n=it.level
    set text(font:if n==4{face}else{sans},size:(15pt,14pt,12pt,12pt,12pt).at(n - 1,default:12pt),weight:if n==4{"regular"}else{"bold"})
    set par(first-line-indent:0pt,leading:6pt,justify:false)
    align(if n==1{center}else{left},block(above:if n==1{18pt}else{0pt},below:0pt,sticky:true,it))
  }
  let section(t,body,listed:true)={
    new();heading(t,numbering:none,outlined:listed);body
  }
  let kw(t,x,sep,f:sans)=if x.len()>0{
    v(18pt);block({set par(first-line-indent:0pt);text(t,font:f,size:15pt,weight:"bold");x.join(sep)})
  }
  let body=nodes(slots.body)
  let has-front=body.any(root) or ("abstract","abstract-en").any(k=>slots.at(k,default:none) not in (none,[]))
  set page(..sheet,header:none,footer:if has-front{folio}else{none},footer-descent:5mm,numbering:none)
  counter(page).update(1)
  if "abstract" in slots{section([摘　　要],{slots.abstract;kw([关键词：],meta.keywords_list,"；")},listed:false)}
  if "abstract-en" in slots{
    set text(font:latin-serif,lang:"en")
    section(c([Abstract],n:15pt,f:latin-serif),{slots.at("abstract-en");kw([Keywords: ],meta.keywords_en_list.map(x=>{let a=x.clusters();upper(a.at(0,default:""))+a.slice(calc.min(1,a.len())).join()}),"; ",f:latin-serif)},listed:false)
  }
  if body.any(root){
    show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
      #it.body()#h(.3em)#box(width:1fr,it.fill)#h(.3em)#context numbering(phase(it.element.location()),..counter(page).at(it.element.location()))
    ]))
    section([目　　录],pad(left:2em,outline(title:none,depth:3,indent:1em)),listed:false)
  }
  [#metadata(none)<nuaa-before>];pagebreak(weak:true,to:"odd");[#metadata(none)<nuaa-after>];set page(header:head,header-ascent:5mm,footer:folio)
  counter(page).update(1);[#metadata(none)<nuaa-ug-body>]
  counter(heading).update(0)
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:sans,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table): f=>{
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let n=h.children.len()
        let repeat=table.cell(colspan:n,inset:0pt,context if here().page()>f.location().page() and f.numbering!=none{
          block(above:0pt,below:0pt,inset:(bottom:6pt),cen([表 #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))（续）],n:10.5pt))
        })
        table(columns:(1fr,)*n,table.header(repeat,table.hline(stroke:1.2pt),..h.children,
          table.hline(stroke:.5pt)),..it.children.slice(1),table.hline(stroke:1.2pt))
      }else{it}
    }
    f
  }
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:4pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  set math.equation(supplement:[式],number-align:right)
  show math.equation:set par(leading:0pt)
  set footnote(numbering:i=>context{
    let ns=query(footnote)
    let x=ns.at(i - 1,default:none)
    str(if x==none{1}else{ns.slice(0,i).filter(n=>n.location().page()==x.location().page()).len()})
  })
  show footnote.entry:set text(font:face,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:0pt)
  let reset()={
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
  }
  let series(items,appendix:false)={
    let n=0
    let first=if appendix{items.position(root)}else{none}
    for (idx,x) in items.enumerate(){
      if first!=none and idx < first{continue}
      if root(x){
        new();reset();n+=1
        if appendix{
          let prefix=if idx==first{items.slice(0,idx)}else{()}

          let h=heading([附录 #numbering("A",n)　#x.body],numbering:none)
          let tag=x.at("label",default:none)
          if tag==none{h}else{[#h#tag]}
          counter(heading).update((n,0))
          {set heading(numbering:(..xs)=>numbering("A.1",..xs.pos()));set figure(numbering:k=>numbering("A.1",n,k));set math.equation(numbering:k=>[(#numbering("A.1",n,k))]);prefix.join()}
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
    section([参考文献],render-bib(slots.bibliography,size:10.5pt,leading:3pt,entry-spacing:0pt,hanging-indent:7.5mm))
  }
  if "appendix" in slots{
    let xs=nodes(slots.appendix)
    series(if xs.any(root){xs}else{(heading([]),)+xs},appendix:true)
  }
  if "abstract-long-zh" in slots{section([详细中文摘要],slots.at("abstract-long-zh"))}
  if not blind and "acknowledgements" in slots{section([致　　谢],slots.acknowledgements)}
}
