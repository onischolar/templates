
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let kind="grad"
  let grad=kind=="grad";let sce=kind=="sce";let ug=not grad
  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let p(k)=if blind{""}else{g(k)}
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let name=names.join("、")
  let doc=grad and g("doctoral")==true
  let pro=grad and g("professional")==true
  let school="南昌大学"
  let face=latin-serif+zh-serif
  let ko=latin-serif.slice(0,-2)+zh-sans
  let margin=if grad{(y:38mm,x:32mm)}else{(y:25.4mm,left:36.7mm,right:26.7mm)}
  let sheet=(paper:"a4",margin:margin)
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let root(x)=x.func()==heading and x.depth==1
  let body=nodes(slots.body)
  let cen(c,n:12pt,f:face,w:"regular")=align(center,{set par(first-line-indent:0pt,spacing:0pt,leading:3pt,justify:false);text([#c],font:f,size:n,weight:w)})
  let txt(c,n:12pt,f:face,w:"regular")=align(left,{set par(first-line-indent:0pt,spacing:0pt,leading:3pt,justify:false);text([#c],font:f,size:n,weight:w)})
  let leaf(c,m:margin)=page(paper:"a4",margin:m,header:none,footer:none,numbering:none,c)
  let new()=pagebreak(weak:true)
  let advisor=p("advisor");let co=p("co_advisor");let advisor-rank=p("advisor_rank")
  let def=g("date");let ct=meta.title;let et=g("title_en")
  let degree=if doc{"博士"}else{"硕士"}
  let h-cn=[摘　要];let h-en=if grad{[ABSTRACT]}else{[Abstract]};let h-ack=if grad{[致　谢]}else{[致谢]};let h-bib=[参考文献]
  let chapter(..xs)={
    let q=xs.pos()
    if q.len()==1{if grad{[第 #q.first() 章]}else{[第#numbering("一",q.first())章]}}
    else if q.len()>4{[（#q.last()）]}else{numbering("1.1",..q)}
  }
  show:oni-academic-defaults
  set document(author:names,title:ct)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:if grad{8pt}else{12pt*.35},spacing:0pt)
  let linefield(c,n:14pt)=block(width:100%,inset:(bottom:2pt),stroke:(bottom:.5pt),cen(c,n:n))
  let rows(fields,sz:14pt)=grid(columns:(36mm,1fr),row-gutter:11pt,align:horizon,..fields.map(((k,v))=>(txt(k,n:sz),linefield(v,n:sz))).flatten())
  if not blind and g("cover_pdf")!=""{oni-embed-pdf-pages(g("cover_pdf"),pages:(1,))}
  else if grad and blind{leaf({
    v(25pt);cen(school,n:18pt,f:zh-serif,w:"bold");v(6pt);cen([盲审学位论文],n:22pt,f:zh-serif,w:"bold");v(23pt)
    txt([编号：#g("blind_number")],n:14pt);v(83pt);cen(ct,n:20pt,f:zh-serif,w:"bold");v(61pt)
    txt([学科、专业名称：#g("major")],n:14pt);v(13pt);txt([学科、专业代码：#g("major_code")],n:14pt);v(19pt)
    let choices=("学术型博士","学术型硕士","全日制专业型博士","全日制专业型硕士","非全日制专业型硕士","同等学力申请临床医学博士专业学位","同等学力人员申请硕士学位")
    let selected=if g("review_category")!=""{g("review_category")}else if pro{if doc{choices.at(2)}else{choices.at(3)}}else{if doc{choices.first()}else{choices.at(1)}}
    txt([种类（在相应方框内打√）：],n:14pt);v(7pt)
    for opt in choices{pad(left:17pt,txt(opt + if opt==selected{" ☑"}else{" □"},n:14pt));v(5pt)}
  },m:(top:30mm,bottom:22mm,x:41mm))}
  else if grad{leaf({
    grid(columns:(1fr,1fr),row-gutter:4pt,txt([分类号：#g("classification")]),txt([密级：#g("confidentiality")]),txt([U D C：#g("udc")]),txt([学号：#p("student_id")]))
    v(73pt)
    cen(if pro{[南 昌 大 学 专 业 学 位　　#degree 研 究 生]}else{[南 昌 大 学　　　　　#degree 研 究 生]},n:16pt,f:zh-sans,w:"bold")
    v(15pt);cen([学 位 论 文],n:24pt,f:zh-sans,w:"bold");v(22pt)
    cen(ct,n:16pt,f:zh-sans,w:"bold");v(8pt);cen(et,n:14pt,f:latin-serif,w:"bold");v(28pt);cen(name,n:14pt);v(13pt)
    let ff=(("培养单位（院、系）：",p("department")),("指导教师姓名、职称：",[ #advisor　#advisor-rank]))
    let dd=if pro{(("指导教师姓名、职称：",[ #co　#p("co_advisor_rank")]),("专业学位种类：",g("degree_name")),("专业领域名称：",g("major")))}else{(("申请学位的学科门类：",g("degree_name")),("学科专业名称：",g("major")))+(if co!=""{(("副指导教师姓名、职称：",[ #co　#p("co_advisor_rank")]),)}else{()})}
    grid(columns:(44mm,1fr),row-gutter:6pt,align:horizon,..(ff+dd+(("论文答辩日期：",g("defense_date")),)).map(((k,v))=>(txt(k),txt(v))).flatten())
    v(16pt);align(right,block(width:89mm,{txt([答辩委员会主席：#p("chair")]);v(6pt);txt([评　阅　人：#p("reviewers")])}))
    v(20pt);align(right,txt(def))
  },m:(top:22mm,bottom:20mm,x:26mm))}
  else{leaf({
    if not sce{align(right,txt([密级：#g("confidentiality")],n:12pt))}
    v(if sce{19pt}else{11pt})
    align(center,image("wordmark.png",width:65.9mm,height:18.8mm))
    v(2pt);cen([NANCHANG UNIVERSITY],n:14pt,f:latin-serif,w:"bold");v(15pt)
    if sce{cen([#(if g("graduation_year")!=""{[#g("graduation_year")届]})高等学历继续教育],n:30pt);v(5pt);cen([毕业论文（设计）],n:30pt)}
    else{cen([学 士 学 位 论 文],n:30pt);v(5pt);cen([THESIS OF BACHELOR],n:14pt,f:latin-serif)}
    v(13pt);if g("year_range")!=""{cen([（#g("year_range")）],n:14pt)};v(15pt)
    align(center,image("seal.png",width:33.3mm,height:33.3mm));v(24pt)
    rows((("题　　目：",ct),),sz:16pt);v(20pt)
    rows(if sce{(("教 学 点：",p("study_center")),("学　　号：",p("student_id")),("学生姓名：",name),("专　　业：",g("major")),("指导教师：",[ #advisor　职称：#advisor-rank]))}
      else{(("学　　院：",[ #p("department")　系 #p("division")]),("专业班级：",g("major")),("学生姓名：",[ #name　学号：#p("student_id")]),("指导教师：",[ #advisor　职称：#advisor-rank]),("起讫日期：",def))})
  },m:(top:23mm,bottom:18mm,x:39mm))}
  if not blind and not sce{
    if g("declaration_pdf")!=""{oni-embed-pdf-pages(g("declaration_pdf"),pages:(1,))}
    else{leaf({
      v(18pt)
      if grad{cen([一、学位论文独创性声明],n:18pt,f:zh-fangsong,w:"bold")}
      else{cen([南 昌 大 学],n:18pt);v(10pt);cen([学士学位论文原创性申明],n:18pt,f:zh-serif,w:"bold")}
      v(18pt)
      if grad{[本人声明所呈交的学位论文是本人在导师指导下进行的研究工作及取得的研究成果。据我所知，除了文中特别加以标注和致谢的地方外，论文中不包含其他人已经发表或撰写过的研究成果，也不包含为获得南昌大学或其他教育机构的学位或证书而使用过的材料。与我一同工作的同志对本研究所做的任何贡献均已在论文中作了明确的说明并表示谢意。]}
      else{[本人郑重申明：所呈交的论文是本人在导师的指导下独立进行研究所取得的研究成果。除了文中特别加以标注引用的内容外，本论文不包含任何其他个人或集体已经发表或撰写的成果。对本文的研究作出重要贡献的个人和集体，均已在文中以明确方式表明。本人完全意识到本申明的法律后果由本人承担。]}
      v(12pt);txt([#(if grad{"学位论文作者签名（手写）"}else{"作者签名"})：　　　　　　　日期：　　年　月　日]);v(20pt)
      cen(if grad{[二、学位论文版权使用授权书]}else{[学位论文版权使用授权书]},n:18pt,f:if grad{zh-fangsong}else{zh-serif},w:"bold");v(12pt)
      [本学位论文作者完全了解#(if grad{school}else{"学校"})有关保留、使用学位论文的规定，#(if grad{"同意学校有权"}else{"同意学校"})保留并向国家有关部门或机构送交论文的复印件和电子版，允许论文被查阅和借阅。本人授权南昌大学可以将本学位论文的全部或部分内容编入有关数据库进行检索，可以采用影印、缩印或扫描等复制手段保存和汇编本学位论文。]
      if grad{
        [同时授权北京万方数据股份有限公司和中国学术期刊（光盘版）电子杂志社将本学位论文收录到《中国学位论文全文数据库》和《中国优秀博硕士学位论文全文数据库》中全文发表，并通过网络向社会公众提供信息服务，同意按“章程”规定享受相关权益。]
        v(12pt);txt([学位论文作者签名（手写）：　　　　　导师签名（手写）：#linebreak()签字日期：　　年　月　日　　　　　签字日期：　　年　月　日])
        v(12pt)
        {
          set par(first-line-indent:0pt,leading:3pt,spacing:0pt,justify:false)
          let cell(c,span:1)=table.cell(colspan:span,align:left+top,c)
          let tick(on)=box(width:9pt,height:9pt,stroke:.5pt,align(center,if on{text([√],size:9pt,fill:black)}))
          let sid=p("student_id").clusters().chunks(6).map(x=>x.join()).join(sym.zws)
          table(columns:(87fr,112fr,51fr,132fr,98fr,161fr),inset:3pt,stroke:.4pt,align:center+horizon,
            [论文题目],cell(ct,span:5),[姓名],cell(name),[学号],cell(sid),[论文级别],cell([博士#tick(doc)　硕士#tick(not doc)]),
            [院/系/所],cell(p("department"),span:2),[专业],cell(g("major"),span:2),
            [E_mail],cell(p("author_email"),span:5),cell([备注：#g("confidentiality")],span:6))
        }
        txt([□公开　□保密（向校学位办申请获批准为“保密”，　　 年　月后公开）],n:10.5pt)
      }else{
        v(10pt);txt([本学位论文属于：　保密□，在　年解密后适用本授权书。#linebreak()　　　　　　　　不保密□。#linebreak()（请在以上相应方框内打“√”）])
        v(10pt);txt([作者签名：　　　　　　　　　日期：#linebreak()导师签名：　　　　　　　　　日期：])
      }
    },m:(top:24mm,bottom:16mm,x:32mm))}
  }
  let section(t,c,key:none,listed:true)={
    new()
    [#metadata(if key==none{t}else{key})<ncu-head>]
    heading(t,numbering:none,outlined:listed)
    c
  }
  let pg(loc)={
    let f=query(<ncu-front>).at(0,default:none)
    let b=query(<ncu-body>).at(0,default:none)
    let is-body=b!=none and loc.page()>=b.location().page()
    let a=if is-body{b}else{f}
    numbering(if is-body{"1"}else{"I"},if a==none{1}else{calc.max(1,loc.page()-a.location().page()+1)})
  }
  let head=context {
    let marks=query(<ncu-head>).filter(q=>q.location().page()<=here().page())
    let q=marks.at(-1,default:none)
    let head-text=if q==none{[]}else{q.value}
    cen(head-text,n:10.5pt,f:if head-text==[Abstract]{latin-serif}else{face})
    if grad{v(2pt);line(length:100%,stroke:.55pt)}
  }
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:if grad{8pt}else{12pt*.35},spacing:if grad{8pt}else{12pt*.35})
  set page(..sheet,header:head,header-ascent:if grad{8mm}else{10.4mm},footer:context cen(pg(here()),n:10.5pt,f:latin-serif),footer-descent:if grad{8mm}else{7.9mm},numbering:none)
  set heading(numbering:chapter)
  show heading: it=>{
    let level=it.level
    let n=if grad{(16pt,14pt,13pt,12pt).at(level - 1,default:12pt)}else{14pt}
    let f=if it.body==h-en{latin-serif}else if grad{ko}else{face}
    let caps=if it.numbering==none{it.body}else{context [#counter(heading).display(it.numbering)#h(1em)#it.body]}
    set par(first-line-indent:0pt,spacing:0pt,leading:if grad{0pt}else{n*.35},justify:false)
    let blockhead=block(above:if grad{if level<=2{24pt}else{12pt}}else{12pt},below:if grad and level==1{18pt}else{6pt},sticky:true,
      text(caps,font:f,size:if ug and it.body==[目　录]{15pt}else{n},weight:if grad or it.body==[目　录]{"bold"}else{"regular"}))
    align(if level==1{center}else{left},blockhead)
  }
  let kw(t,k,sep)=if k.len()>0{v(8pt);block({set par(first-line-indent:0pt);strong(t);k.join(sep)})}
  [#metadata(none)<ncu-front>]
  if "abstract" in slots{
    [#metadata([摘要])<ncu-head>]
    if ug{
      cen(ct,n:18pt,f:face,w:"bold");v(12pt)
      if not blind{
        grid(columns:(1fr,1fr),align:center+horizon,row-gutter:7pt,
          cen([专　业：#g("major")],n:10.5pt),cen([学　号：#p("student_id")],n:10.5pt),
          cen([学生姓名：#name],n:10.5pt),cen([指导教师：#advisor],n:10.5pt))
      }
    }
    heading(if grad{h-cn}else{[摘要]},numbering:none,outlined:ug and not sce)
    slots.abstract;kw([关键词：],meta.keywords_list,"；")
  }
  if "abstract-en" in slots{
    new();[#metadata([Abstract])<ncu-head>];set text(font:latin-serif,lang:"en")
    if ug{cen(et,n:18pt,f:latin-serif,w:"bold");v(10pt)}
    heading(h-en,numbering:none,outlined:ug and not sce)
    slots.at("abstract-en");kw(if grad{[Key Words: ]}else{[Keyword: ]},meta.keywords_en_list,if grad{"; "}else{"；"})
  }
  if body.any(root){
    show outline.entry: it=>link(it.element.location(),it.indented(it.prefix(),[#it.body()#h(.3em)#box(width:1fr,it.fill)#h(.25em)#context pg(it.element.location())]))
    section([目　录],outline(title:none,depth:if sce{2}else{3},indent:if grad{2em}else if sce{0pt}else{1em}),key:[目录],listed:false)
  }
  if "symbols" in slots{section([符号说明],slots.symbols)}
  if grad and blind and doc and "innovation" in slots{section([论文创新点概述],slots.innovation,listed:false)}
  new();[#metadata(none)<ncu-body>];counter(heading).update(0)
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:0pt,spacing:0pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table): f=>context{
    let token=("ncu-table-start",f.location())
    show figure.caption.where(position:top):cap=>block(width:100%,sticky:true,{metadata(token);cap})
    set text(size:if grad{9pt/.85}else{12pt})
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let n=h.children.len()
        let repeat=table.cell(colspan:n,inset:0pt,context{let anchor=query(metadata).find(x=>x.value==token);if anchor!=none and here().page()>anchor.location().page(){cen([续表],n:10.5pt);v(4pt)}})
        table(columns:(1fr,)*n,table.header(repeat,table.hline(stroke:1.5pt),..h.children,table.hline(stroke:.5pt)),
          ..it.children.slice(1),table.hline(stroke:1.5pt))
      }else{it}
    }
    f
  }
  set table(stroke:none,align:center+horizon,inset:(x:3pt,y:4pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:0pt,spacing:0pt)
  set math.equation(supplement:[式],number-align:right)
  show math.equation.where(block:true):it=>pad(left:24pt,align(left,it))
  let foot-n(i)=("","①","②","③","④","⑤","⑥","⑦","⑧","⑨","⑩","⑪","⑫","⑬","⑭","⑮","⑯","⑰","⑱","⑲","⑳").at(i,default:[（#i）])
  set footnote(numbering:if grad{foot-n}else{"1"})
  set footnote.entry(separator:line(length:25%,stroke:.4pt))
  show footnote.entry:set text(font:face,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt)
  let reset()={counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)}
  let series(items,app:false)={
    let n=0
    let k=if app{items.position(root)}else{none}
    let prefix=if k!=none and k>0{items.slice(0,k)}else{()}
    let anchor=prefix.last(default:none)
    let anchored=anchor!=none and anchor.func()==(context {}).func()
    if anchored{anchor}
    for x in (if k!=none{items.slice(k)}else{items}){
      if root(x){
        if n>0 or app{new()}
        reset();n+=1
        if app{
          [#metadata([附录])<ncu-head>]
          let h=heading([附录 #numbering("A",n)　#x.body],numbering:none)
          let l=x.at("label",default:none)
          if l==none{h}else{[#h#l]}
          counter(heading).update((n,0))
          if n==1{for q in (if anchored{prefix.slice(0,-1)}else{prefix}){set figure(numbering:k=>numbering("A1",1,k));set math.equation(numbering:k=>[（#numbering("A1",1,k)）]);q}}
        }else{
          [#metadata([#chapter(n)#h(.5em)#x.body])<ncu-head>]
          x
        }
      }else{
        let q=calc.max(1,n);let f=if app{"A1"}else if grad{"1.1"}else{"1-1"}
        set figure(numbering:k=>numbering(f,q,k))
        set math.equation(numbering:k=>[（#numbering(f,q,k)）])
        x
      }
    }
  }
  series(body)
  let thanks()=if not blind and "acknowledgements" in slots{
    section(h-ack,{
      if grad{set text(font:zh-fangsong);set par(leading:4pt,spacing:4pt);slots.acknowledgements}
      else{slots.acknowledgements}
      if grad and g("thanks_date")!=""{v(10pt);align(right,[#name#linebreak()#g("thanks_date")])}
    },key:[致谢])
  }
  if grad{thanks()}
  if slots.bibliography not in (none,[]){section(h-bib,{
    set text(font:face,size:if grad{10.5pt}else{12pt})
    render-bib(slots.at("bib_manual", default: none),leading:if grad{5.5pt}else{12pt*.35},entry-spacing:0pt,hanging-indent:if grad{2em}else{1.5em})
    if slots.bib_entries.len()>0{oni-bib-default(entries:slots.bib_entries,mode:"hanging",hanging-indent:if grad{2em}else{1.5em},leading:if grad{5.5pt}else{12pt*.35},entry-spacing:0pt)}
  })}
  if "appendix" in slots{
    let xs=nodes(slots.appendix)
    series(if xs.any(root){xs}else{(heading(depth:1,[]),)+xs},app:true)
  }
  if ug{thanks()}
  if grad and not blind and "publications" in slots{section([攻读学位期间的研究成果],{
    set text(size:10.5pt);set par(leading:5.5pt,first-line-indent:0pt)
    slots.publications
  })}
  if grad and not blind and g("spine")==true{leaf({
    let t=ct+"　"+name+"　"+school;let letters=t.clusters()
    let scale=calc.min(14pt,550pt/calc.max(1,letters.len())-1pt)
    align(center,stack(dir:ttb,spacing:1pt,..letters.map(a=>text(a,font:ko,size:scale,weight:"bold"))))
  },m:(y:50mm,x:32mm))}
}
