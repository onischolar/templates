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
  let track=if g("programme")=="自学考试"{"哈尔滨工程大学高等教育自学考试本科生毕业论文"}else{"哈尔滨工程大学高等学历继续教育本科生毕业论文"}
  leaf({
    set text(font:profile.body-font,size:12pt)
    set par(leading:6pt,spacing:0pt,first-line-indent:0pt,justify:false)
    v(18pt)
    if not blind and g("student_id")!=""{align(right,[学　号　 #g("student_id")])}
    if g("classification")!=""{align(right,[密　级　 #g("classification")])}
    v(54pt)
    centered(track,n:18pt)
    v(36pt)
    centered(meta.title,n:22pt,f:zh-sans,w:"bold")
    v(1fr)
    let fields=(("专　业　名　称",if blind{""}else{g("major")}),("学　生　姓　名",if names.len()==0{""}else{names.join("、")}),
      ("指　导　教　师",if blind{""}else{g("advisor")}))
    for (label,value) in fields.filter(it=>it.last()!=""){
      align(center,block(width:71%,[#text(size:15pt)[#label：#value]]));v(7.5pt)
    }
    v(54pt)
    centered([哈尔滨工程大学],n:18pt,f:zh-kai)
    if g("date")!=""{centered(g("date"),n:15pt)}
    v(.55fr)
  })
  if not blind and g("statement_pdf")!=""{oni-embed-pdf-pages(g("statement_pdf"),pages:range(1,calc.max(1,calc.floor(meta.at("statement_pages",default:1)))+1))}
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
      footer:folio(profile.front-number),footer-descent:profile.footer-descent,numbering:profile.front-number)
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
    let first=content.position(root)
    if first==none{section(profile.appendix-title,[]);reset();series(content,appendix:true)}
    else{
      let intro=content.slice(0,first)
      if intro.len()>0 and repr(intro.last().func())=="context"{intro.pop()}
      series((content.at(first),)+intro+content.slice(first+1),appendix:true)
    }
  }
  if not profile.ack-before-appendix{ack()}
}
