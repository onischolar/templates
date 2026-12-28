#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let b=meta.is_blind
  let priv(k)=if b{""}else{g(k)}
  let private-name(k)=if b{"*"}else{g(k)}
  let ns=if b{()}else{meta.authors.map(x=>x.name)}
  let a=if b{"*"}else{ns.join("、")}
  let face=latin-serif+zh-serif
  let sans=latin-serif.slice(0,-2)+zh-sans
  let page-spec=(paper:"a4",margin:25mm)
  let new()=pagebreak(weak:true)
  let nodes(x)=if x.func()==[].func(){x.children}else{(x,)}
  let is-chapter(x)=x.func()==heading and x.depth==1
  let cen(c,n:12pt,f:face,w:"regular")=align(center,{
    set par(first-line-indent:0pt,leading:5.6pt,spacing:0pt,justify:false)
    text([#c],size:n,font:f,weight:w)
  })
  let clean(x)=page(..page-spec,header:none,footer:none,numbering:none,x)
  let verso()=if g("print_twoside")==true{clean([])}
  let underrule(x)=block(width:100%,stroke:(bottom:.4pt),inset:(bottom:2pt),cen(x))
  let rows(rs)=block(inset:(x:25mm),{
    set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
    grid(columns:(49mm,1fr),row-gutter:8pt,
      ..rs.map(((k,v))=>(text([#k],size:12pt),underrule(v))).flatten())
  })
  let identity=(("学位申请人姓名",a),("所在学院",priv("school")))
  let advisors=(("校内导师姓名及职称",private-name("supervisor")),("校外导师姓名及职称",private-name("co_supervisor")))
  let statement-line(c,indent:0pt)=block(inset:(left:indent),{set par(first-line-indent:0pt);c})
  let period=("论文提交日期",priv("submit_date"))
  let signature(x)=statement-line([#x：#h(30mm)日期：　年　月　日])
  show:oni-academic-defaults
  set document(title:meta.title,author:ns)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:11.4pt,spacing:0pt,justify:true)
  clean({
    set par(first-line-indent:0pt,justify:false)
    set text(font:sans);grid(columns:(auto,25mm,1fr,auto,35mm),column-gutter:7pt,row-gutter:8pt,
      [学校代号],underrule([10536]),[],[学　号],underrule(priv("student_id")),
      [分类号],underrule(g("classification")),[],[密　级],underrule(g("access")))
    v(13mm);align(center,image("wordmark.png",width:65mm))
    v(8mm);cen([硕士学位论文],n:22pt,f:sans,w:"bold")
    v(10mm);cen(meta.title,n:22pt,f:sans,w:"bold")
    v(16mm);rows(identity+(("专业学位类别",g("degree_category")),("专业学位专业领域",g("field")))+advisors+(period,))
  });verso()
  clean({
    set par(first-line-indent:0pt,leading:6pt,justify:false)
    [学校代号：10536];parbreak();[学号：#priv("student_id")];parbreak();[密级：#g("access")]
    v(30pt);cen([长沙理工大学专业硕士学位论文],n:18pt,f:sans,w:"bold")
    v(30pt);cen(meta.title,n:22pt,f:sans,w:"bold");v(36pt)
    rows(identity+advisors+(("专业学位专业领域",g("field")),period,("论文答辩日期",priv("defense_date")),("答辩委员会主席",priv("chair"))))
  });verso()
  clean({
    set text(font:latin-serif,lang:"en")
    v(31.2pt);cen(g("title_en"),n:15pt,f:latin-serif);v(19.5pt)
    cen([by],f:latin-serif);cen(private-name("author_en"),f:latin-serif)
    v(15.6pt);cen(priv("previous_degree_en"),f:latin-serif);v(15.6pt)
    cen([A thesis submitted in partial satisfaction of the],f:latin-serif)
    cen([Requirements for the professional degree of],f:latin-serif)
    cen(g("degree_en"),f:latin-serif);cen([in],f:latin-serif)
    cen(g("field_en"),f:latin-serif);cen([in],f:latin-serif)
    cen([Changsha University of Science & Technology],f:latin-serif)
    v(31.2pt);cen([Supervisor],f:latin-serif)
    cen(private-name("supervisor_en"),f:latin-serif)
    cen([Associate Supervisor: #private-name("co_supervisor_en")],f:latin-serif)
    v(23.4pt);cen(priv("submit_date_en"),f:latin-serif)
  });verso()
  if not b{
    if priv("statement_pdf")!=""{oni-embed-pdf-pages(priv("statement_pdf"),pages:(1,))}
    else if slots.at("declaration",default:none) not in (none,[],[ ]) {clean(slots.declaration)}
    else{clean({
      cen([长沙理工大学],n:16pt,f:sans,w:"bold")
      cen([学位论文原创性声明],n:16pt,f:sans,w:"bold");v(12pt)
      [本人郑重声明：所呈交的论文是本人在导师的指导下独立进行研究所取得的研究成果。除了文中特别加以标注引用的内容外，本论文不包含任何其他个人或集体已经发表或撰写的成果作品。对本文的研究做出重要贡献的个人和集体，均已在文中以明确方式标明。本人完全意识到本声明的法律后果由本人承担。]
      v(15.6pt);signature("作者签名");v(23.4pt)
      cen([学位论文版权使用授权书],n:16pt,f:sans,w:"bold");v(10pt)
      [本学位论文作者完全了解学校有关保留、使用学位论文的规定，同意学校保留并向国家有关部门或机构送交论文的复印件和电子版，允许论文被查阅和借阅。本人授权长沙理工大学可以将本学位论文的全部或部分内容编入有关数据库进行检索，可以采用影印、缩印或扫描等复制手段保存和汇编本学位论文。同时授权中国科学技术信息研究所将本论文收录到《中国学位论文全文数据库》，并通过网络向社会公众提供信息服务。]
      v(8pt);statement-line([本学位论文属于])
      statement-line([1.保密□，在#underline(h(2em))年解密后适用本授权书。],indent:2em)
      statement-line([2.不保密□。],indent:2em)
      statement-line([（请在以上相应方框内打“√”）],indent:2em)
      v(15.6pt);signature("作者签名");v(15.6pt);signature("导师签名")
    })};verso()
  }
  let body=nodes(slots.body)
  let chap(..xs)=if xs.pos().len()==1{[第 #xs.pos().first() 章]}else{numbering("1.1",..xs.pos())}
  set heading(numbering:chap)
  show heading:it=>{
    let l=it.level
    let ab=it.body==[摘　要] or it.body==[ABSTRACT]
    let n=if ab{18pt}else if it.body==[插图索引] or it.body==[附表索引]{16pt}else if l==1{14pt}else{12pt}
    set text(font:if it.body==[ABSTRACT]{latin-serif}else{sans},size:n,weight:"bold")
    set par(first-line-indent:0pt,leading:3.6pt,justify:false)
    let v=if l==1{14pt}else if l==2{12pt}else{6pt}
    align(if l==1{center}else{left},block(above:if ab{31.2pt}else{v},below:if ab{15.6pt}else{v},sticky:true,it))
  }
  let sec(t,x,list:true)={new();heading(t,numbering:none,outlined:list);x}
  let front="I"
  let foot(pat)=context cen(counter(page).display(pat),n:10.5pt)
  let mainmark(loc)={
    let m=query(<csust-main>).at(0,default:none)
    if m!=none and loc.page()>=m.location().page(){"1"}else{front}
  }
  show outline:set par(leading:8pt,spacing:0pt)
  show outline.entry:it=>link(it.element.location(),it.indented(if it.element.func()==heading and it.level==1{text(it.prefix(),font:sans)}else{it.prefix()},[
    #text(it.body(),font:if it.level==1 and it.element.func()==heading{sans}else{face},size:12pt)
    #h(.25em)#box(width:1fr,it.fill)#h(.25em)#context numbering(mainmark(it.element.location()),..counter(page).at(it.element.location()))
  ]))
  let front-foot=context{
    let end=query(<csust-front-end>).at(0,default:none)
    if end==none or here().page()<=end.location().page(){foot(front)}
  }
  set page(..page-spec,header:none,footer:front-foot,footer-descent:6mm,numbering:none)
  set par(first-line-indent:(amount:2em,all:true),leading:11.4pt,spacing:11.4pt,justify:true)
  counter(page).update(1)
  if "abstract" in slots{
    sec([摘　要],{
      slots.abstract
      if meta.keywords_list.len()>0{v(19.5pt);[#text([关键词：],font:sans,weight:"bold")#meta.keywords_list.join("；")]}
    })
  }
  if "abstract-en" in slots{
    sec([ABSTRACT],{
      set text(font:latin-serif,lang:"en")
      set par(first-line-indent:0pt,spacing:23.4pt)
      slots.at("abstract-en")
      if meta.keywords_en_list.len()>0{parbreak();[#strong[Key Words: ]#meta.keywords_en_list.join("; ")]}
    })
  }
  if body.any(is-chapter){
    new();cen([目　录],n:16pt,f:sans,w:"bold");v(14pt)
    outline(title:none,depth:3,indent:2em)
    sec([插图索引],outline(title:none,target:figure.where(kind:image)))
    sec([附表索引],outline(title:none,target:figure.where(kind:table)))
  }
  if g("print_twoside")==true{[#metadata(none)<csust-front-end>]}
  new()
  if g("print_twoside")==true{pagebreak(weak:true,to:"odd")}
  let runhead=context{
    let odd=calc.odd(counter(page).get().first())
    let h=query(heading.where(level:1)).filter(x=>x.numbering!=none and x.location().page()<=here().page()).at(-1,default:none)
    let t=if not odd{[硕士学位论文]}else if h==none{[]}else{[#numbering(h.numbering,..counter(heading).at(h.location()))　#h.body]}
    cen(t,n:10.5pt);v(1.5pt);line(length:100%,stroke:1.5pt)
  }
  set page(..page-spec,header:if body.any(is-chapter){runhead}else{none},header-ascent:5mm,footer:foot("1"),footer-descent:6mm,numbering:none)
  counter(page).update(1);[#metadata(none)<csust-main>]
  counter(heading).update(0)
  set figure.caption(separator:h(.65em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table): set block(breakable:true)
  show figure.where(kind:table):f=>{
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let n=h.children.len()
        let r=table.cell(colspan:n,inset:0pt,context if here().page()>f.location().page() and f.numbering!=none{
          cen([续表 #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))],n:10.5pt,w:"bold");v(5pt,weak:false)
        })
        table(columns:(1fr,)*n,table.header(r,table.hline(stroke:1.2pt),..h.children,table.hline(stroke:.5pt)),..it.children.slice(1),table.hline(stroke:1.2pt))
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
  let spread(items,app:false,offset:0)={
    let k=if app{offset}else{0}
    if app and not items.any(is-chapter){new();restart();k+=1;heading([附录 #numbering("A",k)],numbering:none);counter(heading).update((k,))}
    for x in items{
      if is-chapter(x){
        new();restart();k+=1
        if app{
          let h=heading([附录 #numbering("A",k)　#x.body],numbering:none)
          let a=x.at("label",default:none)
          if a==none{h}else{[#h#a]}
          counter(heading).update((k,))
        }else{x}
      }else{
        let j=calc.max(1,k)
        set figure(numbering:n=>numbering(if app{"A.1"}else{"1.1"},j,n))
        set math.equation(numbering:n=>[(#numbering(if app{"A.1"}else{"1.1"},j,n))])
        if app{set heading(numbering:"A.1");x}else{x}
      }
    }
  }
  spread(body)
  new();set page(..page-spec,header:none,footer:foot("1"),footer-descent:6mm,numbering:none)
  if slots.bibliography!=none and slots.bibliography!=[]{sec([参考文献],render-bib(slots.bibliography,size:10.5pt,leading:10pt,entry-spacing:0pt,hanging-indent:2em))}
  if not b and "acknowledgements" in slots{sec([致　谢],slots.acknowledgements)}
  let pub=not b and "publications" in slots and slots.publications!=[]
  let prj=not b and "projects" in slots and slots.projects!=[]
  let a-count=0
  if pub{a-count+=1;sec([附录 #numbering("A",a-count)　攻读学位期间的主要研究成果],slots.publications)}
  if prj{a-count+=1;sec([附录 #numbering("A",a-count)　攻读学位期间主持（参与）的科研（实践）项目],slots.projects)}
  if "appendix" in slots{spread(nodes(slots.appendix),app:true,offset:a-count)}
}
