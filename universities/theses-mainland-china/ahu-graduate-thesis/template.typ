#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let p(k)=if blind{""}else{g(k)}
  let ns=if blind{()}else{meta.authors.map(x=>x.name)}
  let face=latin-serif+zh-serif
  let sans=zh-sans
  let doctoral=g("degree")=="博士"
  let prof=g("degree")=="专业硕士"
  let humanities=g("humanities")==true
  let deg=if doctoral{"博士"}else{"硕士"}
  let thesis=if prof{"专业硕士学位论文"}else{deg+"学位论文"}
  let degree-en=if doctoral{"Doctor of Philosophy"}else{"Master"}
  let title=[#meta.title#if g("subtitle")!=""{linebreak();[——#g("subtitle")]}]
  let id=if p("student_id")!=""{"10357"+str(p("student_id"))}else{""}
  let supervisors=(p("advisor"),p("coadvisor")).filter(x=>x!="").join("、")
  let paper=(paper:"a4",margin:25mm)
  let leaf(c)=page(..paper,header:none,footer:none,numbering:none,c)
  let duplex=g("print_duplex")==true
  let endnotes=g("endnotes")==true
  let blank()=leaf(box(height:1pt))
  let front(c)={leaf(c);if duplex{blank()}}
  let cen(c,n:16pt,f:face,w:"bold")=align(center,{
    set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:0pt)
    text([#c],size:n,font:f,weight:w)
  })
  let new()=pagebreak(weak:true)
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let h1(x)=x.func()==heading and x.depth==1
  let sec(..xs)={
    let a=xs.pos();let i=a.last()
    if not humanities{
      if a.len()==1{[第#numbering("一",i)章#h(.6em)]}else{numbering("1.1",..a)}
    }else if a.len()==1{[#numbering("一",i)、]}
    else if a.len()==2{[（#numbering("一",i)）]}
    else if a.len()==3{[#i、]}else{[（#i）]}
  }
  show:oni-academic-defaults
  set document(title:meta.title,author:ns)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let fld(c)=text([#c],font:face,size:14pt)
  let linefield(c)=block(width:100%,inset:(bottom:2pt,x:4pt),stroke:(bottom:.5pt),text([#c],font:face,size:13pt))
  let mark()={
    align(left,grid(columns:(1fr,auto),row-gutter:3pt,align:left+horizon,
      fld([中图分类号：#g("clc")]),fld(g("secrecy")),
      fld([论 文 编 号：#id]),[]))
  }
  if not blind{
    front({
      set par(first-line-indent:0pt,justify:false)
      mark();v(1fr)
      cen(thesis,n:26pt);v(16mm)
      cen(title,n:25pt);v(.65fr)
      let rows=(("作者姓名",ns.join("、")), (if prof{"专业学位类别"}else{"一级学科"},g("primary_subject")),
        (if prof{"专业学位领域"}else{"二级学科"},g("secondary_subject")),("指导教师",supervisors))
      align(center,block(width:125mm,grid(columns:(39mm,1fr),row-gutter:12pt,align:left+horizon,
        ..rows.map(((k,v))=>(fld(k),linefield(v))).flatten())))
      v(.25fr)
    })
    front({
      set text(font:latin-serif)
      v(1fr);cen(g("title_en"),n:22pt,f:latin-serif);v(30mm)
      cen([A Dissertation Submitted for the Degree of #degree-en],n:14pt,f:latin-serif,w:"regular")
      v(.9fr);cen([Candidate: #p("author_en")],n:15pt,f:latin-serif,w:"regular");v(25pt)
      cen([Supervisor: #p("advisor_en")],n:15pt,f:latin-serif,w:"regular");v(.8fr)
    })
    front({
      set par(first-line-indent:0pt,justify:false)
      mark();v(1fr);cen([#deg　学　位　论　文],n:18pt);v(14mm)
      cen(title,n:24pt);v(.8fr)
      let rows=(("作者姓名",ns.join("、"),"申请学位级别",g("degree_field")),
        ("指导教师姓名",supervisors,"职　　称",p("advisor_rank")),
        (if prof{"专业名称"}else{"学科专业"},g("major"),"研究方向",g("research")),
        ("论文提交日期",p("submit_date"),"论文答辩日期",p("defense_date")))
      grid(columns:(34mm,1fr,34mm,1fr),row-gutter:10pt,align:left+horizon,
        ..rows.map(((kl,vl,kr,vr))=>(fld(kl),linefield(vl),fld(kr),linefield(vr))).flatten())
      if p("study_from")!="" or p("study_to")!=""{
        v(10pt);grid(columns:(34mm,1fr),align:left+horizon,fld([学习时间自]),linefield([#p("study_from") 起至 #p("study_to") 止]))
      }
      if g("subject_code")!="" or p("award_date")!=""{
        v(10pt);grid(columns:(34mm,1fr,34mm,1fr),align:left+horizon,
          fld([学科分类号]),linefield(g("subject_code")),fld([学位授予日期]),linefield(p("award_date")))
      }
      v(.3fr)
    })
    if p("statement_pdf")!=""{
      oni-embed-pdf-pages(p("statement_pdf"),pages:(1,));if duplex{blank()}
    }else if "declaration" in slots{front(slots.declaration)}
    else{front({
      v(19pt);cen([独创性声明]);v(14pt)
      [本人声明所呈交的学位论文是本人在导师指导下进行的研究工作及取得的研究成果。据我所知，除了文中特别加以标注和致谢的地方外，论文中不包含其他人已经发表或撰写过的研究成果，也不包含为获得安徽大学或其他教育机构的学位或证书而使用过的材料。如有学术不端行为，一切后果由本人承担，与导师和安徽大学无关。]
      v(16mm);grid(columns:(1fr,1fr),[学位论文作者签名：],[签字日期：　　　年　　月　　日])
      v(20mm);cen([学位论文版权使用授权书]);v(14pt)
      [本学位论文作者完全了解安徽大学有关保留、使用学位论文的规定，有权保留并向国家有关部门或机构送交论文的复印件和磁盘，允许论文被查阅和借阅。本人授权安徽大学可以将学位论文的全部或部分内容编入有关数据库进行检索，可以采用影印、缩印或扫描等复制手段保存、汇编学位论文。]
      parbreak();[（保密的学位论文在解密后适用本授权书）]
      v(12mm);grid(columns:(1fr,1fr),row-gutter:8pt,[学位论文作者签名：],[导师签名：],
        [签字日期：　　　年　　月　　日],[签字日期：　　　年　　月　　日])
    })}
  }
  let body(loc)=query(<ahu-body>).find(x=>x.location().page()<=loc.page())
  let fmt(loc)=numbering(if body(loc)==none{"I"}else{"1"},..counter(page).at(loc))
  let hdr=context{
    let ch=body(here())
    if ch!=none{
      let n=here().page() - ch.location().page() + 1
      let last=query(heading.where(level:1)).filter(x=>x.location().page()>=ch.location().page() and x.location().page()<=here().page()).at(-1,default:none)
      let t=if calc.rem(n,2)==1 or last==none{("安徽大学"+deg+"学位论文")}
      else if last.numbering==none{last.body}
      else{[#numbering(last.numbering,..counter(heading).at(last.location()))　#last.body]}
      cen(t,n:9pt,w:"regular")
    }
  }
  set page(..paper,header:hdr,header-ascent:7mm,
    footer:context cen(fmt(here()),n:10.5pt,w:"regular"),footer-descent:7mm,numbering:none)
  set heading(numbering:sec)
  show heading:h=>{
    let l=h.level
    let abs=h.body==[摘　要] or h.body==[Abstract]
    set text(font:if h.body==[Abstract]{latin-serif}else if abs{sans}else{face},
      size:(16pt,14pt,12pt).at(l - 1,default:12pt),weight:"bold")
    set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:0pt)
    align(if l==1{center}else{left},block(above:8pt,below:8pt,sticky:true,h))
  }
  counter(page).update(1)
  let first=true
  if "abstract" in slots{
    heading([摘　要],numbering:none,outlined:false);v(7pt);slots.abstract
    if meta.keywords_list.len()>0{parbreak();[ #text([关键词：],font:sans,weight:"bold")#meta.keywords_list.join("，")]}
    first=false
  }
  if "abstract-en" in slots{
    if not first{new()}
    heading([Abstract],numbering:none,outlined:false);v(7pt)
    {set text(font:latin-serif,lang:"en");slots.at("abstract-en")
      if meta.keywords_en_list.len()>0{parbreak();[*Key words:* #meta.keywords_en_list.join(", ")]}}
    first=false
  }
  show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
    #it.body() #box(width:1fr,it.fill) #context fmt(it.element.location())
  ]))
  let xs=nodes(slots.body)
  if xs.any(h1){
    if not first{new()}
    heading([目　录],numbering:none,outlined:false)
    {set par(first-line-indent:0pt,spacing:6pt,leading:6pt);outline(title:none,depth:3,indent:1em)}
    first=false
  }
  if g("lists")==true{
    if not first{new()}
    heading([图清单],numbering:none,outlined:false)
    {set par(first-line-indent:0pt);outline(title:none,target:figure.where(kind:image))}
    new();heading([表清单],numbering:none,outlined:false)
    {set par(first-line-indent:0pt);outline(title:none,target:figure.where(kind:table))}
    first=false
  }
  if "symbols" in slots{
    if not first{new()}
    heading([主要符号表],numbering:none,outlined:false);slots.symbols;first=false
  }
  if not first{new()}
  counter(page).update(1);counter(heading).update(0);[#metadata(none)<ahu-body>]
  set figure.caption(separator:h(.8em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:3pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):f=>{
    show table:it=>{
      let r=it.children.at(0,default:none)
      if r!=none and r.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let n=r.children.len()
        let cont=table.cell(colspan:n,inset:0pt,context if here().page()>f.location().page() and f.numbering!=none{
          block(width:100%,inset:(bottom:5pt),cen([表 #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))（续）],n:10.5pt))
        })
        table(columns:(1fr,)*n,table.header(cont,table.hline(stroke:1pt),..r.children.map(strong),table.hline(stroke:.5pt)),
          ..it.children.slice(1),table.hline(stroke:1pt))
      }else{it}
    }
    f
  }
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:5.8pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:0pt)
  set math.equation(supplement:[式],number-align:right)
  show math.equation:set par(leading:0pt)
  set footnote(numbering:i=>[注#i])
  show footnote.entry:set text(font:face,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt)
  let nt=counter("ahu-endnote")
  set footnote.entry(separator: none, clearance: 0pt, gap: 0pt) if endnotes
  show footnote.entry:n=>if endnotes{[]}else{n}
  show footnote:n=>if not endnotes{n}else{
    nt.step()
    context{
      let i=nt.get().first()
      [#metadata((i,n.body))<ahu-endnote>]
      link(label("ahu-endnote-"+str(i)),super([注#i]))
    }
  }
  let notes=context if query(<ahu-endnote>).len()>0{
    new();heading([注释],numbering:none)
    for q in query(<ahu-endnote>){
      let (i,b)=q.value
      [#metadata(i)#label("ahu-endnote-"+str(i))]
      block({set par(first-line-indent:0pt);link(q.location(),[注#i]);h(1em);b})
    }
  }
  let section(t,c)={new();heading(t,numbering:none);c}
  let series(xs,ap:false)={
    let j=0
    if ap and not xs.any(h1){new();heading([附录 A],numbering:none);j=1}
    for x in xs{
      if h1(x){
        new();j+=1
        counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
        let prefix=if ap{[附录 #numbering("A",j)　#x.body]}else{x.body}
        if ap or x.body==[结论]{
          let h=heading(prefix,numbering:none)
          let a=x.at("label",default:none)
          if a==none{h}else{[#h#a]}
        }else{x}
      }else{
        let k=calc.max(j,1)
        let fmt=if ap{"A1"}else{"1.1"}
        set figure(numbering:i=>numbering(fmt,k,i))
        set math.equation(numbering:i=>[(#numbering(fmt,k,i))])
        x
      }
    }
  }
  series(xs)
  if "conclusion" in slots{section([结论],slots.conclusion)}
  if slots.bibliography!=none and slots.bibliography!=[]{section([参考文献],render-bib(slots.bibliography,size:12pt,leading:6pt))}
  if "appendix" in slots{series(nodes(slots.appendix),ap:true)}
  if not blind{
    if "publications" in slots or (doctoral and "projects" in slots){
      section(if doctoral{[攻读博士学位期间取得的研究成果]}else{[攻读硕士学位期间取得的学术成果]},{
        set heading(numbering:none,outlined:false)
        if "publications" in slots{
          if doctoral{heading([攻读博士学位期间取得的学术成果],level:2)}
          slots.publications
        }
        if doctoral and "projects" in slots{
          heading([攻读博士学位期间参与的主要科研项目],level:2)
          slots.projects
        }
      })
    }
    if "acknowledgements" in slots{section([致　谢],slots.acknowledgements)}
    if "biography" in slots{section([作者简介],slots.biography)}
  }
  notes
  if g("cover_paper")==true and not blind{
    leaf({
      let spin(v)=rotate(90deg,reflow:true,text([#v],font:face,size:14pt))
      let runs(v,k)={
        let a=v.clusters()
        range(0,a.len(),step:k).map(i=>spin(a.slice(i,calc.min(i+k,a.len())).join("")))
      }
      align(center,grid(rows:(116mm,43mm,54mm),align:(center+top,center+horizon,center+bottom),
        stack(dir:ltr,spacing:2pt,..runs(meta.title,22)),stack(dir:ltr,spacing:2pt,..runs(ns.join("、"),8)),
        spin([安徽大学　#g("finish_date")])))
    })
  }
  if not blind and g("secrecy")!="" and p("secrecy_approval")!=""{oni-embed-pdf-pages(p("secrecy_approval"))}
}
