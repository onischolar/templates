#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let margin=if meta.at("double_sided",default:false){(top:30mm,bottom:25mm,inside:35mm,outside:25mm)}else{(top:30mm,bottom:25mm,left:35mm,right:25mm)}
  let sheet=(paper:"a4",margin:margin)
  let face=latin-serif+zh-serif
  let g(k)=meta.at(k,default:"")
  let anonymous=meta.is_blind
  let dbl=g("double_sided")==true
  let special=g("special_engineering")==true
  let phd=g("doctoral")==true and not special
  let prof=g("professional")==true or special
  let deg=(if phd{"博士"}else{"硕士"})+(if prof{"专业"}else{""})+"学位论文"
  let p(k)=if anonymous{""}else{g(k)}
  let ns=if anonymous{()}else{meta.authors.map(a=>a.name)}
  let author=ns.join("、")
  let chapter(..xs)=[#numbering("1.1",..xs.pos())#h(1em)]
  let split-caption(c)={
    let before=[];let after=none
    for x in (if c.func()==[].func(){c.children}else{(c,)}){
      if after!=none{after+=x}
      else if x.func()==text and x.text.contains("｜"){
        let v=x.text.split("｜")
        before+=text(v.first());after=text(v.slice(1).join("｜"))
      }else{before+=x}
    }
    (before,after)
  }
  let root(x)=x.func()==heading and x.depth==1
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let cen(body,n:12pt,font:face,w:"regular")=align(center,{
    set par(first-line-indent:0pt,spacing:0pt,leading:6pt,justify:false)
    text([#body],size:n,font:font,weight:w)
  })
  let leaf(c,head:none)=page(..sheet,header:head,header-ascent:15mm,footer:none,numbering:none,c)
  let back()=if dbl{leaf(box(width:0pt,height:0pt))}
  let blank(loc)=dbl and query(<bjtu-end>).any(x=>x.location().page()==loc.page()-1) and query(<bjtu-start>).any(x=>x.location().page()==loc.page()+1)
  let running(t)=context if not blank(here()){
    let lhs=if anonymous{[]}else{[北京交通大学#deg]}
    let h1=if dbl{cen(if calc.odd(here().page()){t}else{lhs},n:10.5pt)}
      else{grid(columns:(auto,1fr),text(lhs,size:10.5pt),align(right,text(t,size:10.5pt)))}
    move(dy:5mm,stack(dir:ttb,spacing:2pt,h1,line(length:100%,stroke:.4pt)))
  }
  let degree-name()={
    if special{cen([工程硕博士培养改革专项试点],n:18pt,w:"bold");v(4pt)}
    set text(tracking:3pt)
    cen(deg,n:22pt,w:"bold")
  }
  let titles()={
    cen(meta.title,n:15pt)
    if g("title_en")!=""{v(15pt);cen(g("title_en"),n:15pt,font:latin-serif)}
  }
  let rows(xs)={
    set text(size:14pt)
    set par(first-line-indent:0pt,leading:5pt,justify:false)
    grid(columns:(auto,1fr,auto,1fr),row-gutter:10pt,column-gutter:5pt,..xs)
  }
  let on-body(loc)={
    let start=query(<bjtu-grad-body>).at(0,default:none)
    start!=none and loc.page()>=start.location().page()
  }
  let fmt(loc)=if on-body(loc){"1"}else{"i"}
  let folio=context if not blank(here()){cen(counter(page).display(fmt(here())),n:9pt)}
  show: oni-academic-defaults
  set document(title:meta.title,author:ns)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:0pt,justify:true)
  leaf({
    v(18mm)
    if not anonymous{align(center,image("wordmark.png",width:107.7mm))}else{v(27.8mm)}
    v(14pt);degree-name();v(1fr);titles();v(1fr)
    if not anonymous{
      cen([作者姓名：#author],n:14pt);v(10pt)
      if special{cen([联合培养企业：#g("company")],n:14pt);v(10pt)}
      cen([#(if special{"校内导师："}else{"指导教师："})#g("advisor")],n:14pt)
      if special{v(10pt);cen([企业导师：#g("enterprise_advisor")],n:14pt)}
    }
    v(1fr)
    if not anonymous{cen([北京交通大学],n:14pt);v(10pt)}
    cen(g("date"),n:14pt)
  });back()
  if not anonymous{
    if g("authorization_pdf")!=""{oni-embed-pdf-pages(g("authorization_pdf"),pages:(1,))}
    else{leaf({
      cen([学位论文版权使用授权书],n:16pt,font:zh-sans,w:"bold")
      v(18pt)
      if special{[本学位论文是研究生在北京交通大学与联合培养企业攻读工程硕博士专项硕士研究生学位期间完成的成果，依托北京交通大学与联合培养企业的科研合作及平台开展，知识产权归属北京交通大学与联合培养企业共有。];parbreak()}
      [本学位论文作者#(if special{[、导师及联合培养企业]})完全了解北京交通大学有关保留、使用学位论文的规定。特授权北京交通大学可以将学位论文的全部或部分内容编入有关数据库进行检索，提供阅览服务，并采用影印、缩印或扫描等复制手段保存、汇编以供查阅和借阅。同意学校向国家有关部门或机构送交论文的复印件和磁盘。学校可以为存在馆际合作关系的兄弟高校用户提供文献传递服务和交换服务。]
      parbreak();[（保密的学位论文在解密后适用本授权说明）];v(30mm)
      grid(columns:(1fr,1fr),row-gutter:15pt,[学位论文作者签名：],[导师签名：],[签字日期：],[签字日期：])
      if special{v(15pt);[联合培养企业（盖章）：]}
    })}
    back()
    if special and "enterprise-evaluation" in slots{
      leaf({cen([企业评价意见],n:16pt,font:zh-sans,w:"bold");v(18pt);slots.at("enterprise-evaluation")});back()
    }
  }
  counter(page).update(1)
  set page(..sheet,header:none,footer:folio,footer-descent:10mm,numbering:none)
  {
    set par(first-line-indent:0pt)
    grid(columns:(1fr,1fr),
      if not anonymous{[学校代码：10004]},align(right,if g("classification")!=""{[密级：#g("classification")]}))
    v(32pt)
    if not anonymous{cen([北京交通大学],n:42pt,font:zh-kai);v(8pt)}
    degree-name();v(1fr);titles();v(1fr)
    if not anonymous{
      rows(([作者姓名：],author,[学号：],g("student_id"),
        [#(if special{"校内导师："}else{"导师姓名："})],g("advisor"),[职称：],g("advisor_rank"),
        ..(if special{([联合培养企业：],g("company"),[关键领域：],g("key_field"),[企业导师：],g("enterprise_advisor"),[职称：],g("enterprise_rank"))}else{()}),
        [#(if prof{"专业学位类别："}else{"学位类别："})],g("degree_type"),[学位级别：],if phd{"博士"}else{"硕士"},
        [#(if prof{"专业领域："}else{"学科专业："})],g("major"),[研究方向：],g("research")))
    }
    v(1fr);if not anonymous{cen([北京交通大学],n:14pt);v(10pt)};cen(g("date"),n:14pt)
  }
  pagebreak(weak:true)
  if not anonymous and "acknowledgements" in slots{
    cen([致谢],n:16pt,font:zh-sans,w:"bold");v(18pt);slots.acknowledgements;pagebreak(weak:true)
  }
  set heading(numbering:chapter,supplement:[章])
  show heading: it=>{
    let l=it.level
    set text(font:zh-sans,weight:"bold",size:(16pt,15pt,14pt,12pt).at(l - 1,default:12pt))
    set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
    align(if l==1{center}else{left},block(above:24pt,below:18pt,sticky:true,it))
  }
  let header=context {
    let h=query(heading.where(level:1).before(here())).at(-1,default:none)
    let here-title=query(heading.where(level:1)).filter(x=>x.location().page()==here().page()).at(0,default:h)
    let title=if here-title==none{[]}else if here-title.numbering==none{here-title.body}else{
      [#numbering(here-title.numbering,..counter(heading).at(here-title.location()))　#here-title.body]
    }
    running(title)
  }
  let recto()=if dbl{
    [#metadata(none)<bjtu-end>];pagebreak(weak:true,to:"odd");[#metadata(none)<bjtu-start>]
  }else{pagebreak(weak:true)}
  let title(t,c,listed:true)={
    recto();heading(t,numbering:none,outlined:listed);c
  }
  let kw(tag,x,sep)=if x.len()>0{
    v(5mm)
    block({set par(first-line-indent:0pt);strong(tag);x.join(sep)})
  }
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  let body=nodes(slots.body)
  set page(..sheet,header:header,header-ascent:15mm,footer:folio,footer-descent:10mm,numbering:none)
  if "abstract" in slots or "abstract-en" in slots or body.any(root){
    if "abstract" in slots{title([摘要],{slots.abstract;kw([关键词：],meta.keywords_list,"；")})}
    if "abstract-en" in slots{
      show heading:set text(font:latin-serif)
      set text(font:latin-serif,lang:"en")
      title([ABSTRACT],{slots.at("abstract-en");kw([KEYWORDS: ],meta.keywords_en_list,"; ")})
    }
    if "preface" in slots{title([序言],slots.at("preface"))}
    if body.any(root){
      show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
        #text(it.body(),weight:if it.level==1{"bold"}else{"regular"})#h(.3em)#box(width:1fr,it.fill)#h(.3em)#context numbering(fmt(it.element.location()),..counter(page).at(it.element.location()))
      ]))
      title([目　录],outline(title:none,depth:3,indent:2em),listed:false)
    }
  }
  recto()
  counter(page).update(1)
  [#metadata(none)<bjtu-grad-body>]
  counter(heading).update(0)
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.caption:it=>{
    let (cn,en)=split-caption(it.body)
    if en==none or it.numbering==none{it}
    else{context {
      let n=it.counter.display(it.numbering)
      let table-cap=it.kind==table
      let zh=if table-cap{"表"}else{"图"}
      let english=if table-cap{"Table"}else{"Fig"}
      cen([#zh #n#h(.5em)#cn],n:10.5pt,font:face)
      cen([#english #n#h(.5em)#en],n:10.5pt,font:face)
    }}
  }
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table): f=>{
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        table(columns:(1fr,)*h.children.len(),
          table.header(table.hline(stroke:1.2pt),..h.children,table.hline(stroke:.5pt)),
          ..it.children.slice(1),table.hline(stroke:1.2pt))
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
  let reset()={
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
  }
  let series(items,appendix:false)={
    let n=0
    for x in items{
      if root(x){
        recto();reset();n+=1
        if appendix{
          let h=heading([附录 #numbering("A",n)　#x.body],numbering:none)
          let tag=x.at("label",default:none)
          if tag==none{h}else{[#h#tag]}
          counter(heading).update((n,0))
        }else{x}
      }else{
        let i=calc.max(1,n)
        let f=if appendix{"A-1"}else{"1-1"}
        set heading(numbering:if appendix{(..xs)=>numbering("A.1",..xs.pos())}else{chapter})
        set figure(numbering:k=>numbering(f,i,k))
        set math.equation(numbering:k=>[(#numbering(f,i,k))])
        x
      }
    }
  }
  series(body)
  if slots.bibliography!=none and slots.bibliography!=[]{
    title([参考文献],render-bib(slots.bibliography,size:10.5pt,leading:5.5pt,entry-spacing:0pt))
  }
  if "appendix" in slots{
    let xs=nodes(slots.appendix)
    if not xs.any(root){title([附　录],[]);reset()}
    series(xs,appendix:true)
  }
  if "index" in slots{title([索引],slots.at("index"))}
  if anonymous and "achievements-blind" in slots{title([攻读学位期间取得的研究成果],slots.at("achievements-blind"))}
  if not anonymous{
    if "biography" in slots or "publications" in slots{
      title([作者简历及攻读#(if phd{"博士"}else{"硕士"})学位期间取得的研究成果],{
        slots.at("biography",default:[]);slots.at("publications",default:[])
      })
    }
    if g("statement_pdf")!=""{recto();oni-embed-pdf-pages(g("statement_pdf"),pages:(1,))}
    else{set par(spacing:0pt);title([独创性声明],{
      [本人声明所呈交的学位论文是本人在导师指导下进行的研究工作和取得的研究成果，除了文中特别加以标注和致谢之处外，论文中不包含其他人已经发表或撰写过的研究成果，也不包含为获得北京交通大学或其他教育机构的学位或证书而使用过的材料。与我一同工作的同志对本研究所做的任何贡献均已在论文中作了明确的说明并表示了谢意。]
      v(20pt);[学位论文作者签名：　　　　　　　　签字日期：　　　　　　　]
    })}
    if "dataset" in slots{title([学位论文数据集],slots.at("dataset"))}
  }
}
