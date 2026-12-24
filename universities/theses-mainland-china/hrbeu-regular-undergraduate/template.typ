#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:), slots:(:))={
  let profile=(
    paper:"a4", margin:(x:25mm,y:28mm), body-font:latin-serif+zh-serif,
    body-size:12pt, pitch:22pt, chapter-size:18pt, heading-sizes:(18pt,15pt,14pt,12pt),
    toc-depth:3, toc-indent:2em, front-number:"I", body-number:"1", footer-descent:4mm,
    cover-heading:[学士学位论文], statement:none, front-header:none, main-header:none,
    report-fields:(("学号","student_id"),("专业","major"),("指导教师","advisor"),("日期","date")),
    appendix-title:[附　录], ack-before-appendix:true,
  )
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let g(k)=meta.at(k,default:"")
  let leaf(c)=page(paper:profile.paper,margin:profile.margin,header:none,footer:none,numbering:none,c)
  let new()=pagebreak(weak:true)
  let centered(c,n:12pt,f:zh-serif,w:"regular")={
    set text(font:f,size:n,weight:w)
    set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
    align(center,c)
  }
  let chapter(..args)={
    let xs=args.pos()
    if xs.len()==1{[第#xs.first()章]}else{numbering("1.1",..xs)}
  }
  let root(x)=x.func()==heading and x.depth==1
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let line-height=profile.pitch - profile.body-size
  let centered-title(t,f:zh-sans)=centered(t,n:profile.chapter-size,f:f,w:"bold")
  let folio(n)=context centered(counter(page).display(n),n:10.5pt)

  show: oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(font:profile.body-font,size:profile.body-size,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:line-height,spacing:line-height,justify:true)
  let track="哈尔滨工程大学本科生毕业论文"
  let private(k)=if blind{""}else{g(k)}
  let who=if names.len()==0{""}else{names.join("、")}
  let info()={
    set text(size:12pt,font:profile.body-font)
    set par(first-line-indent:0pt,spacing:0pt,leading:6pt)
    align(right,stack(dir:ttb,spacing:3pt,
      ..(("学　号",private("student_id")),("密　级",g("classification")))
        .filter(it=>it.last()!="").map(((k,v))=>[#k　#v])))
  }
  let fields(pairs,n:15pt,bold:false)={
    let rows=pairs.filter(it=>it.last()!="")
    if rows.len()>0{
      set text(size:n,font:profile.body-font,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,spacing:0pt,leading:5pt,justify:false)
      align(center,block(width:82%,grid(columns:(7em,1fr),column-gutter:1em,row-gutter:8pt,
        ..rows.map(((k,v))=>(if bold{strong(k)}else{k},v)).flatten())))
    }
  }
  let paper-title()={
    centered(meta.title,n:22pt,f:zh-sans,w:"bold")
    if g("subtitle")!=""{v(8pt);centered([——#g("subtitle")],n:18pt,f:zh-sans,w:"bold")}
  }
  leaf({
    v(18pt);info()
    v(54pt);centered(track,n:18pt)
    v(36pt);paper-title()
    v(1fr)
    fields((("院（系）名称",private("department")),("专业名称",private("major")),("学生姓名",who),
      ("指导教师",private("advisor"))))
    v(54pt);centered([哈尔滨工程大学],n:18pt,f:zh-kai)
    if g("date")!=""{v(6pt);centered(g("date"),n:15pt)}
    v(.55fr)
  })
  if not blind and meta.at("print_spine",default:false){
    leaf(align(center+horizon,block(width:10mm,height:224mm,{
      set text(font:profile.body-font,size:12pt,weight:"bold")
      set par(first-line-indent:0pt,spacing:0pt,leading:0pt)
      let column(t)={
        let cs=t.clusters()
        if cs.len()>0{
          let n=calc.max(1,calc.ceil(cs.len()/24))
          grid(columns:(1fr,)*n,column-gutter:0pt,align:center,
            ..range(calc.ceil(cs.len()/n)).map(i=>range(n).map(j=>cs.at(24*j+i,default:""))).flatten())
        }
      }
      column(meta.title);v(1fr);column(who);v(1fr);column("哈尔滨工程大学")
    })))
  }
  leaf({
    v(18pt);info();v(54pt);paper-title()
    if g("title_en")!=""{v(18pt);centered(g("title_en"),n:22pt,f:latin-serif,w:"bold")}
    v(1fr)
    fields((("学生姓名",who),("所在学院",private("department")),("所在专业",private("major")),
      ("指导教师",private("advisor")),("职称",private("rank")),("所在单位",private("affiliation_title")),
      ("论文提交日期",g("submit_date")),("论文答辩日期",g("defend_date")),("学位授予单位","哈尔滨工程大学")),n:14pt,bold:true)
    v(1fr)
  })
  if not blind{
    if g("statement_pdf")!=""{
      oni-embed-pdf-pages(g("statement_pdf"),pages:range(1,calc.max(1,calc.floor(meta.at("statement_pages",default:1)))+1))
    }else{
      leaf({
        v(22pt)
        centered([哈尔滨工程大学本科毕业设计（论文）原创性声明],n:18pt,f:zh-sans,w:"bold")
        v(22pt)
        [本人郑重声明：在哈尔滨工程大学攻读学士学位期间，所提交的毕业设计（论文）《#meta.title》，是本人在导师指导下独立进行研究工作所取得的成果。对本文的研究工作做出重要贡献的个人和集体，均已在文中以明确方式注明，其它未注明部分不包含他人已发表或撰写过的研究成果，不存在购买、由他人代写、剽窃和伪造数据等作假行为。本人完全意识到本声明的法律结果由本人承担。]
        v(32pt)
        [作者签名：　　　　　　　　　日　期：　　　　年　　月　　日]
      })
    }
  }
  let running(title)=move(dy:2.5mm,stack(dir:ttb,spacing:1.5pt,
    block(width:100%,centered(title,n:10.5pt,f:profile.body-font)),
    line(length:100%,stroke:.5pt),line(length:100%,stroke:2.5pt)))
  let front-head=context running(if calc.even(here().page()){track}else{meta.title})
  let chapter-head=context {
    let page-no=here().page()
    let hs=query(heading.where(level:1))
    let same=hs.filter(h=>h.location().page()==page-no)
    let h=if same.len()>0{same.first()}else{query(heading.where(level:1).before(here())).at(-1,default:none)}
    running(if calc.even(page-no){track}else if h==none{meta.title}else if h.numbering==none{if h.body==[结论]{h.body}else{meta.title}}else{
      [#numbering(h.numbering,..counter(heading).at(h.location())) #h.body]
    })
  }

  set heading(numbering:chapter)
  show heading:it=>{
    let level=it.level
    let size=profile.heading-sizes.at(level - 1,default:12pt)
    set text(font:zh-sans,size:size,weight:"bold")
    set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
    set align(if level==1{center}else{left})
    block(sticky:true,above:11pt,below:11pt,it)
  }
  let section(title,body,listed:true,english:false)={
    new()
    if english{centered(title,n:18pt,f:latin-serif,w:"bold");v(22pt)}
    else{heading(title,numbering:none,outlined:listed)}
    body
  }
  let keyword(tag,words,sep)=if words.len()>0{
    v(profile.pitch)
    block({set par(first-line-indent:0pt);strong(tag);words.join(sep)})
  }
  let body=nodes(slots.body)
  let front="abstract" in slots or "abstract-en" in slots or body.any(root)
  if front{
    set page(paper:profile.paper,margin:profile.margin,header:front-head,header-ascent:6.7mm,
      footer:none,numbering:none)
    counter(page).update(1)
    if "abstract" in slots{
      section([摘　要],{slots.abstract;keyword([关键词：],meta.keywords_list,"；")},listed:false)
    }
    if "abstract-en" in slots{
      set text(font:latin-serif,lang:"en")
      section([Abstract],{slots.at("abstract-en");keyword([Keywords: ],meta.keywords_en_list,"; ")},listed:false,english:true)
    }
    if body.any(root){
      show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
        #text(it.body(),font:if it.level==1{zh-sans}else{zh-serif})
        #h(.35em)#box(width:1fr,it.fill)#h(.35em)#it.page()
      ]))
      section([目　录],outline(title:none,depth:profile.toc-depth,indent:profile.toc-indent),listed:false)
    }
  }
  new()
  set page(paper:profile.paper,margin:profile.margin,header:chapter-head,header-ascent:6.7mm,
    footer:folio(profile.body-number),footer-descent:profile.footer-descent,numbering:profile.body-number)
  counter(page).update(1)
  counter(heading).update(0)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  set math.equation(supplement:[式])
  show math.equation:set par(leading:0pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  show table:set text(font:profile.body-font,size:10.5pt,top-edge:1em,bottom-edge:0pt)
  show table:set par(first-line-indent:0pt,leading:7.5pt,spacing:0pt)
  set table(align:center+horizon,inset:(x:2pt,y:3.75pt),stroke:(x,y)=>if y>0{(top:.5pt)}else{none})
  show figure.where(kind:table): f=>{
    show table:t=>{
      let h=t.children.at(0,default:none)
      if h!=none and h.func()==table.header and not t.children.any(n=>n.func()==table.hline){
        align(center,block(width:159.4mm,table(columns:(1fr,)*h.children.len(),
          table.header(table.hline(stroke:1.5pt),..h.children,table.hline(stroke:.5pt)),
          ..t.children.slice(1),table.hline(stroke:1.5pt))))
      }else{t}
    }
    f
  }
  show footnote.entry:set text(font:profile.body-font,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt)
  let reset()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  let series(items,appendix:false)={
    let index=0
    for x in items{
      if root(x){
        new();reset();index+=1
        if appendix{
          let title=heading([附录 #numbering("A",index)　#x.body],numbering:none)
          let tag=x.at("label",default:none)
          if tag==none{title}else{[#title#tag]}
          counter(heading).update((index,0))
        }else if x.body==[结论]{heading(x.body,numbering:none)}else{x}
      }else{
        let f=if appendix{"A1"}else{"1-1"}
        let n=calc.max(1,index)
        if appendix{
          set heading(numbering:(..args)=>{
            let seq=args.pos()
            [附#numbering("A",n)#numbering("1.1",..seq.slice(1))]
          })
          set figure(numbering:k=>numbering("A1",n,k))
          set math.equation(numbering:k=>[(#numbering(f,n,k))])
          x
        }else{
          set figure(numbering:k=>numbering("1.1",n,k))
          set math.equation(numbering:k=>[(#numbering(f,n,k))])
          x
        }
      }
    }
  }
  series(body)
  if slots.bibliography!=none and slots.bibliography!=[]{
    section([参考文献],render-bib(slots.bibliography,size:12pt,leading:3.6pt,entry-spacing:1.2pt))
  }
  let ack()=if not blind and "acknowledgements" in slots{section([致　谢],slots.acknowledgements)}
  if not blind and "achievements" in slots{
    section([攻读学士学位期间发表的论文和取得的科研成果],slots.achievements)
  }
  if profile.ack-before-appendix{ack()}
  if "appendix" in slots{
    let content=nodes(slots.appendix)
    if not content.any(root){section(profile.appendix-title,[]);reset()}
    series(content,appendix:true)
  }
  if not profile.ack-before-appendix{ack()}
}
