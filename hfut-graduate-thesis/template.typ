#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let margin=(top:25.4mm,bottom:25.4mm,left:31.75mm,right:31.75mm)
  let sheet=(paper:"a4",margin:(top:25.4mm,bottom:25.4mm,left:30mm,right:30mm))
  let face-page=(paper:"a4",margin:25.4mm)
  let face=latin-serif+zh-serif
  let g(k)=meta.at(k,default:"")
  let anonymous=meta.is_blind
  let p(k)=if anonymous{""}else{g(k)}
  let ns=if anonymous{()}else{meta.authors.map(a=>a.name)}
  let author=ns.join("、")
  let grad=true
  let phd=grad and g("doctoral")==true
  let pro=grad and not phd and g("professional")==true
  let degree=if not grad{"本科毕业设计（论文）"}else if phd{"博士学位论文"}else{"硕士学位论文"}
  let kind=if pro{"专业硕士"}else if g("degree_type")!=""{g("degree_type")}else{"学术硕士"}
  let en=if not grad{"UNDERGRADUATE THESIS"}else if phd{"DISSERTATION"}else{"THESIS"}
  let title-zh=if g("subtitle")==""{meta.title}else{[#meta.title#linebreak()——#g("subtitle")]}
  let major=if pro{"专业名称"}else{"学科专业"}
  let chapter(..xs)=if xs.pos().len()==1{[第#numbering("一",xs.pos().first())章]}else{numbering("1.1",..xs.pos())}
  let root(x)=x.func()==heading and x.depth==1
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let cen(body,n:12pt,font:face,w:"regular")=align(center,{
    set par(first-line-indent:0pt,spacing:0pt,leading:6pt,justify:false)
    text([#body],size:n,font:font,weight:w)
  })
  let leaf(c)=page(..face-page,header:none,footer:none,numbering:none,c)
  let fmt(loc)={
    let start=query(<hfut-body>).at(0,default:none)
    if start!=none and loc.page()>=start.location().page(){"1"}else{"I"}
  }
  let folio=context cen(counter(page).display(fmt(here())),n:10.5pt,font:latin-serif)
  let hdr=context {
    let h1=query(heading.where(level:1)).filter(x=>x.location().page()<=here().page()).last(default:none)
    let label=if not grad{"合肥工业大学本科毕业设计（论文）"}
      else if calc.even(counter(page).get().first()){ "合肥工业大学"+degree }
      else if h1!=none{
        if h1.numbering!=none{[#numbering(h1.numbering,..counter(heading).at(h1.location()))　#h1.body]}else{h1.body}
      }else{[]}
    cen(label,n:10.5pt);v(2pt);line(length:100%,stroke:.4pt)
  }
  show: oni-academic-defaults
  set document(title:meta.title,author:ns)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:0pt,justify:false)
  let duplex=grad and g("duplex")==true
  let back()=if duplex{leaf([])}
  let under(x,n:15pt)=block(width:100%,inset:(bottom:3pt),stroke:(bottom:.4pt),cen(x,n:n))
  let rows(r,span:86mm,n:15pt)=align(center,grid(columns:(auto,span),column-gutter:7pt,row-gutter:7pt,
    ..r.map(((k,v))=>(text([#k：],size:n,weight:"bold"),under(v,n:n))).flatten()))
  let secret=if g("classification")==""{if grad{""}else{"公开"}}else if g("classification")=="公开" or g("secret_period")==""{g("classification")}else{g("classification")+"★"+g("secret_period")}
  let ident()=grid(columns:(auto,34mm,1fr,auto,32mm),row-gutter:5pt,
    ..if grad{([单位代码：],under("10359",n:12pt),[],[密　　级：],under(secret,n:12pt))}else{()},
    [学　　号：],under(p("student_id"),n:12pt),[],if grad{[分 类 号：]}else{[密　　级：]},
    under(if grad{g("class_code")}else{secret},n:12pt))
  leaf({
    ident();v(13mm)
    align(center,image("wordmark.png",height:14mm));v(6pt)
    cen([Hefei University of Technology],n:22pt,font:latin-serif,w:"bold");v(11pt)
    cen(degree,n:if grad{42pt}else{32pt},font:latin-serif.slice(0, -2) + zh-sans,w:"bold");v(6pt)
    cen(en,n:22pt,font:latin-serif,w:"bold");v(1fr)
    if grad{
      let core=(("论文题目",title-zh),)
      let levels=if phd{()}else{(("学位类别",kind),)}
      rows(core+levels+((major,g("major")),("作者姓名",author),("导师姓名",p("advisor")),("完成时间",g("date"))))
    }else{
      rows((("类　　型",if g("design")==true{"设计"}else{"论文"}),("题　　目",title-zh),("专业名称",g("major")),("入学年份",p("entrance_year")),
        ("学生姓名",author),("指导教师",p("advisor")),("学院名称",p("department")),("完成时间",g("date"))))
    }
    v(9pt)
  })
  back()
  let asset(k,pages:1)=if p(k)!=""{oni-embed-pdf-pages(p(k),pages:range(1,calc.max(1,pages)+1))}
  if not grad and not anonymous and p("process_pdf")!=""{asset("process_pdf",pages:meta.at("process_pages",default:1))}
  if phd{
    leaf({
      ident();v(18mm);cen([博 士 学 位 论 文],n:22pt,font:latin-serif.slice(0, -2) + zh-sans,w:"bold")
      v(14pt);cen(title-zh,n:16pt,w:"bold");v(12pt);cen(g("title_en"),n:16pt,font:latin-serif,w:"bold")
      v(1fr)
      rows((("作者姓名",author),("导师姓名",p("advisor")),("申请学位",g("apply_degree")),("培养单位",p("department")),
        ("学科专业",g("major")),("研究方向",g("research")),("提交日期",g("date")),("答辩日期",p("defense_date")),
        ("答辩委员会主席",p("chair")),("评　阅　人",p("reviewers"))),span:96mm,n:14pt)
      v(8pt);cen(g("date"),n:15pt)
    });back()
  }
  leaf({
    v(10mm);cen([合　肥　工　业　大　学],n:22pt,font:latin-serif.slice(0, -2) + zh-sans)
    v(17mm);cen(if grad and not phd{kind+"学位论文"}else{degree},n:22pt,font:latin-serif.slice(0, -2) + zh-sans,w:"bold")
    v(17mm);cen(title-zh,n:22pt,w:"bold");v(1fr)
    if grad{
      let standard=(("作者姓名",author),("指导教师",p("advisor")))
      let extra=if pro{(("校外导师",p("outside_advisor")),)}else if phd{(("申请学位",g("apply_degree")),)}else{()}
      rows(standard+extra+((major,g("major")),("研究方向",g("research"))))
    }else{
      rows((("学生姓名",author),("学生学号",p("student_id")),("指导教师",p("advisor")),("专业名称",g("major")),("学院名称",p("department"))))
    }
    v(1fr);cen(g("date"),n:15pt)
  })
  back()
  leaf({
    v(10mm);cen(if grad{if phd{"A Dissertation"}else{"A Thesis"}}else{[An Undergraduate Thesis]},n:16pt,font:latin-serif)
    v(15mm);cen(g("title_en"),n:18pt,font:latin-serif,w:"bold")
    if not anonymous{v(12pt);cen([By#linebreak()#p("author_en")],n:16pt,font:latin-serif)}
    v(1fr);cen([Hefei University of Technology#linebreak()Hefei, Anhui, P.R. China#linebreak()#g("date_en")],n:16pt,font:latin-serif);v(19mm)
  })
  back()
  if grad and not anonymous{
    if p("defense_pdf")!=""{asset("defense_pdf")}
    else{leaf({
      v(8mm);cen([合 肥 工 业 大 学],n:22pt,font:latin-serif.slice(0, -2) + zh-sans,w:"bold");v(12pt)
      text([本论文经答辩委员会全体委员审查，确认符合合肥工业大学#if phd{"博士"}else{kind}学位论文质量要求。],size:16pt)
      v(18mm);cen([答辩委员会签名（工作单位、职称、姓名）],n:16pt,w:"bold");v(14pt)
      if "committee" in slots{slots.committee}else{
        text([主席：#p("chair")],size:16pt);v(14pt)
        text([委员：],size:16pt)
      }
      v(1fr);text([导师：#p("advisor")],size:16pt)
    })}
    back()
  }
  if not anonymous or grad{
    if p("statement_pdf")!=""{asset("statement_pdf")}
    else{leaf({
      let n=if grad{"学位论文"}else{"毕业设计（论文）"}
      cen(n+"独创性声明",n:18pt,font:latin-serif.slice(0, -2) + zh-sans,w:"bold");v(12pt)
      [本人郑重声明：所呈交的#n 是本人在指导教师指导下进行独立研究工作所取得的成果。据我所知，除了文中特别加以标注和致谢的内容外，论文中不包含其他人已经发表或撰写过的研究成果，也不包含为获得#underline([合肥工业大学])或其他教育机构的学位或证书而使用过的材料。对本文成果做出贡献的个人和集体，本人已在论文中作了明确的说明，并表示谢意。]
      parbreak();[#n 中表达的观点纯属作者本人观点，与合肥工业大学无关。]
      v(10pt);align(right,[作者签名：　　　　　　　签字日期：　年　月　日]);v(16mm)
      cen(n+"版权使用授权书",n:18pt,font:latin-serif.slice(0, -2) + zh-sans,w:"bold");v(12pt)
      [本学位论文作者完全了解#underline([合肥工业大学])有关保留、使用#n 的规定，即：除保密期内的涉密论文外，学校有权保存并向国家有关部门或机构送交论文的复印件和电子光盘，允许论文被查阅或借阅。本人授权#underline([合肥工业大学])可以将本#n 的全部或部分内容编入有关数据库，允许采用影印、缩印或扫描等复制手段保存、汇编#n。]
      parbreak();[（保密的#n 在解密后适用本授权书）];v(12pt)
      grid(columns:(1fr,1fr),row-gutter:6pt,[作者签名：],[指导教师签名：],[签名日期：　年　月　日],[签名日期：　年　月　日])
      if grad and not anonymous{v(10pt);[论文作者毕业去向];v(3pt);[工作单位：　　电话：　　E-mail：];v(3pt);[通讯地址：　　邮政编码：]}
    })}
    back()
  }
  if grad and not anonymous and p("ai_statement_pdf")!=""{asset("ai_statement_pdf",pages:meta.at("ai_statement_pages",default:1));back()}
  set heading(numbering:chapter)
  show heading: it=>{
    let l=it.level
    let f=if l<=2{latin-serif.slice(0, -2) + zh-sans}else{face}
    set text(font:f,size:if l==1{16pt}else{12pt},weight:if l<=3{"bold"}else{"regular"})
    set par(first-line-indent:0pt,leading:2pt,spacing:0pt,justify:false)
    align(if l==1{center}else{left},block(above:if l==1{16pt}else{6pt},below:if l==1{16pt}else{6pt},sticky:true,it))
  }
  let new()=pagebreak(weak:true)
  let title(t,c,listed:true)={new();heading(t,numbering:none,outlined:listed);c}
  let kw(tag,x,sep)=if x.len()>0{
    block({set par(first-line-indent:0pt,justify:false);strong(tag);x.join(sep)})
  }
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:false)
  let body=nodes(slots.body)
  set page(..sheet,header:none,footer:if grad{folio}else{none},footer-descent:10.4mm,numbering:none)
  counter(page).update(1)
  let thanks()=if not anonymous and "acknowledgements" in slots{title([致谢],slots.acknowledgements)}
  if grad{thanks()}
  if "abstract" in slots{title([摘　要],{slots.abstract;kw([关键词：],meta.keywords_list,"；")},listed:grad)}
  if "abstract-en" in slots{title(text([Abstract],font:latin-serif),{
    set text(font:latin-serif);slots.at("abstract-en");kw([Keywords: ],meta.keywords_en_list,"; ")
  },listed:grad)}
  show outline.entry:it=>block(above:0pt,below:0pt,{
    set par(first-line-indent:0pt,leading:8pt,spacing:0pt)
    link(it.element.location(),it.indented(it.prefix(),[
      #it.body()#h(.4em)#box(width:1fr,it.fill)#h(.4em)#context numbering(fmt(it.element.location()),..counter(page).at(it.element.location()))
    ]))
  })
  if body.any(root){title([目　录],outline(title:none,depth:3,indent:1em),listed:false)}
  if g("catalogs")==true{
    title([插图清单],outline(title:none,target:figure.where(kind:image)))
    title([表格清单],outline(title:none,target:figure.where(kind:table)))
  }
  if "symbols" in slots{title([主要符号注释表],slots.symbols)}
  new()
  set page(..sheet,header:hdr,header-ascent:10.4mm,footer:folio,footer-descent:10.4mm,numbering:none)
  counter(page).update(1);[#metadata(none)<hfut-body>]
  counter(heading).update(0)
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure: f=>{
    show block: it=>{
      if f.numbering==none or it.at("above",default:none)!=.35em{it}
      else if it.body.func()==align{
        if f.kind==image{context [#metadata((owner:f.location(),kind:"note",value:it.body))<hfut-caption-extra>]}else{it}
      }else{
        if f.kind==table{context [#metadata((owner:f.location(),kind:"en",value:it.body))<hfut-caption-extra>]}
        else{block(above:.36em,context {
          let n=numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))
          cen([Fig #n #it.body],n:10.5pt,font:latin-serif)
        })}
      }
    }
    show figure.caption: cap=>context {
      let data=query(<hfut-caption-extra>).map(x=>x.value).filter(x=>x.owner==f.location())
      for n in data.filter(x=>x.kind=="note"){n.value}
      cap
      for e in data.filter(x=>x.kind=="en"){
        let n=numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))
        cen([Table #n #e.value],n:10.5pt,font:latin-serif)
      }
    }
    f
  }
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table): f=>{
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let n=h.children.len()
        let repeat=table.cell(colspan:n,inset:0pt,context if grad and here().page()>f.location().page() and f.numbering!=none and f.caption!=none{
          cen([表#numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location())) #f.caption.body（续）],n:10.5pt);v(5pt,weak:false)
        })
        table(columns:(1fr,)*n,
          table.header(repeat,table.hline(stroke:1.2pt),..h.children,table.hline(stroke:.5pt)),
          ..it.children.slice(1),table.hline(stroke:1.2pt))
      }else{it}
    }
    f
  }
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:2.6pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:0pt,spacing:0pt)
  set math.equation(supplement:[式],number-align:right,numbering:n=>[（#n）])
  show math.equation:set par(leading:0pt)
  show footnote.entry:set text(font:face,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt)
  set footnote.entry(separator:line(length:52.5mm,stroke:1pt))
  set footnote(numbering:i=>context {
    let ns=query(footnote)
    let n=ns.at(i - 1,default:none)
    let j=if n==none{1}else{ns.slice(0,i).filter(x=>x.location().page()==n.location().page()).len()}
    if j<=20{("①②③④⑤⑥⑦⑧⑨⑩⑪⑫⑬⑭⑮⑯⑰⑱⑲⑳".clusters()).at(j - 1)}else{str(j)}
  })
  let series(xs,app:false)={
    let i=0
    for x in xs{
      if root(x){
        if not app{new()}
        i+=1
        counter(math.equation).update(0);counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
        if app{
          let h=heading([附录#numbering("A",i)　#x.body],level:1,numbering:none)
          let tag=x.at("label",default:none)
          if tag==none{h}else{[#h#tag]}
        }else{x}
      }else{
        let j=calc.max(i,1)
        let f=if app{"A.1"}else if grad{"1.1"}else{"1-1"}
        set math.equation(numbering:k=>[（#numbering(f,j,k)）])
        set figure(numbering:k=>numbering(f,j,k))
        x
      }
    }
  }
  series(body)
  if slots.bibliography!=none and slots.bibliography!=[]{
    new();heading([参考文献],numbering:none)
    render-bib(slots.bibliography,size:12pt,leading:8pt,entry-spacing:0pt)
  }
  if not grad{thanks()}
  if not grad and "translation" in slots{title([外文资料及译文],slots.translation)}
  if "appendix" in slots{
    new();let xs=nodes(slots.appendix)
    let k=xs.position(root)
    if k==none{heading([附录],numbering:none);series(xs,app:true)}
    else{
      let prefix=xs.slice(0,k)
      let anchor=if prefix.len()>0 and repr(prefix.last().func())=="context"{(prefix.pop(),)}else{()}
      series(anchor+(xs.at(k),)+prefix+xs.slice(k+1),app:true)
    }
  }
  if grad and not anonymous and "publications" in slots{title([攻读学位期间的学术活动及成果清单],slots.publications)}
  if grad and not anonymous and p("classified_approval_pdf")!=""{new();asset("classified_approval_pdf")}
  if not grad and not anonymous and p("defense_pdf")!=""{new();asset("defense_pdf",pages:meta.at("defense_pages",default:1))}
}
