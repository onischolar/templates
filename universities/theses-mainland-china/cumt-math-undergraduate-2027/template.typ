#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let named(k)=if blind{""}else{g(k)}
  let ns=if blind{()}else{meta.authors.map(a=>a.name)}
  let school="中国矿业大学"
  let face=latin-serif+zh-serif
  let sans=zh-sans+latin-serif
  let fs=zh-fangsong
  let sheet=(paper:"a4",margin:(left:31.7mm,right:31.7mm,top:25.4mm,bottom:25.4mm))
  let cn(n)=numbering("一",n)
  let chapter(..xs)=if xs.pos().len()==1{[第#cn(xs.pos().first())章]}else{numbering("1.1",..xs.pos())}
  let root(x)=x.func()==heading and x.at("depth",default:x.at("level",default:1))==1
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let cen(body,n:12pt,font:face,w:"regular")=align(center,{
    set par(first-line-indent:0pt,spacing:0pt,leading:5pt,justify:false)
    text([#body],size:n,font:font,weight:w)
  })
  let leaf(c,m:(left:31.7mm,right:31.7mm,top:25.4mm,bottom:25.4mm))=page(paper:"a4",margin:m,header:none,footer:none,numbering:none,c)
  let back()=if not single{leaf(box(width:0pt,height:0pt))}
  let under(c,f:fs,n:14pt)=block(width:100%,inset:(bottom:4pt,top:2pt),stroke:(bottom:.4pt),{
    cen(if c==""{box(width:1pt,height:1em)}else{c},n:n,font:f)
  })
  let split-caption(c)={
    let before=[];let after=none
    for x in nodes(c){
      if after!=none{after+=x}
      else if x.func()==text and x.text.contains("｜"){
        let v=x.text.split("｜")
        before+=text(v.first());after=text(v.slice(1).join("｜"))
      }else{before+=x}
    }
    (before,after)
  }
  let new()=pagebreak(weak:true)
  let section(t,c,listed:true,toc-key:none)={
    new();let h=heading(t,numbering:none,outlined:listed)
    if toc-key==none{h}else{[#h#label("cumt-fixed-" + toc-key)]}
    c
  }
  let folio-form(loc)={
    let z=query(<cumt-math-body>).at(0,default:none)
    if z!=none and loc.page()>=z.location().page(){"1"}else{"I"}
  }
  let folio=context cen(counter(page).display(folio-form(here())),n:10.5pt,font:latin-serif)
  let header=context {
    let hs=query(heading.where(level:1))
    let h=hs.find(x=>x.location().page()==here().page())
    let h=if h==none{hs.filter(x=>x.location().page() < here().page()).at(-1,default:none)}else{h}
    if h!=none{
      let title=split-caption(h.body).first()
      if h.numbering!=none{
        cen([#numbering(h.numbering,..counter(heading).at(h.location())) #title],n:10.5pt)
      }else{cen(title,n:10.5pt)}
    }
  }
  show:oni-academic-defaults
  set document(title:meta.title,author:ns)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:0pt,justify:true)
  let titles()={
    cen(meta.title,n:22pt,font:sans,w:"bold")
    if g("title_en")!=""{v(8pt);cen(g("title_en"),n:22pt,font:latin-serif)}
  }
  leaf({
    if not blind{align(left,box(width:88mm,height:21mm,clip:true,
      place(top+left,dx:-4.6mm,dy:-23.8mm,image("cumt-cover-lockup.png",width:92.6mm))))}
    v(16pt);cen([本科生毕业论文],n:18pt)
    v(1.3fr);titles();v(1.3fr)
    cen([作　者：#ns.join("、")],n:15pt)
    v(12pt);cen([导　师：#named("advisor")],n:15pt)
    v(1.5fr)
    if not blind{cen(school,n:18pt,font:zh-kai)}
    v(12pt);cen(g("date"),n:18pt,font:zh-kai)
  })
  if not blind{
    leaf({
      v(32pt);cen(school,n:26pt,font:zh-kai)
      v(12pt);cen([本科生毕业论文],n:26pt,font:face,w:"bold")
      v(1fr);titles();v(1fr)
      let fields=(("作　者",ns.join("、")),("学　号",g("student_id")),("导　师",g("advisor")),
        ("职　称",g("advisor_title")),("学　院","数学学院"),("专　业",g("major")))
      grid(columns:(13mm,1fr,13mm,1fr),column-gutter:4pt,row-gutter:13pt,align:left+horizon,
        ..fields.map(((a,b))=>(text(a,font:sans,size:14pt),under(b,f:face))).flatten())
      v(1fr);cen(g("inner_date"),n:14pt)
    })
    if g("statement_pdf")!=""{oni-embed-pdf-pages(g("statement_pdf"),pages:(1,2,3))}
    else{
      let pledge(t,c)=leaf({
        cen(t,n:18pt,font:sans,w:"bold");v(18pt)
        set text(font:zh-kai,size:12pt)
        c
      })
      let sign()={v(23pt);align(right,[作者签名：　　　　　　　　]);align(right,[年　月　日　　　　])}
      pledge([毕业论文原创性声明],{
        [本人郑重声明：所呈交的毕业论文《#meta.title》，是本人在指导教师指导下，在中国矿业大学攻读学位期间进行的研究工作所取得的成果。据我所知，除文中已经标明引用的内容外，本论文不包含任何其他个人或集体已经发表或撰写过的研究成果。本人完全意识到本声明的法律结果由本人承担。]
        sign()
      })
      pledge([中国矿业大学本科毕业论文诚信承诺书],{
        [本人郑重声明：所呈交的毕业设计（论文）是本人在导师的指导下独立进行研究所取得的成果。尽我所知，除了文中特别加以标注和致谢的内容外，本设计（论文）不包含任何其他个人或集体已经发表或撰写的成果作品。对本设计（论文）所涉及的研究工作作出贡献的其他个人和集体，均已在文中以明确方式标明。]
        sign()
      })
      pledge([中国矿业大学毕业论文使用授权声明],{
        [本人完全了解中国矿业大学有关收集、保留和使用本人所送交的毕业设计（论文）的规定，即：本科生在校攻读学位期间毕业设计（论文）工作的知识产权单位属中国矿业大学。学校有权保留并向国家有关部门或机构送交毕业设计（论文）的复印件和电子版，允许论文被查阅和借阅，可以公布论文的全部或部分内容，可以采用影印、缩印或扫描等复制手段保存、汇编论文。保密的论文在解密后适用本声明。]
        v(20pt)
        [论文涉密情况：]
        par([#(if g("restricted")==true{"□"}else{"☑"}) 不保密])
        par([#(if g("restricted")==true{"☑"}else{"□"}) 保密，保密期（起讫日期：#g("restricted_term")）])
        v(20pt);[作者签名：　　　　　　　　　　　导师签名：];par([年　月　日　　　　　　　　　　　年　月　日])
      })
    }
    if "acknowledgements" in slots{leaf({
      cen([致谢],n:18pt,font:sans,w:"bold");v(12pt);set text(font:zh-kai);slots.acknowledgements
    })}
    for (k,t) in (("assignment",[中国矿业大学本科毕业论文任务书]),
      ("supervisor-assessment",[中国矿业大学毕业论文指导教师评阅书]),
      ("examiner-assessment",[中国矿业大学毕业论文评阅教师评阅书]),
      ("defense-record",[中国矿业大学毕业论文答辩及综合成绩])){
      if k in slots{leaf({cen(t,n:18pt,font:sans,w:"bold");v(12pt);slots.at(k)})}
    }
  }
  set heading(numbering:"1.1.1")
  show heading: it=>{
    if it.level>2{block(above:6pt,below:6pt,sticky:true,text(it,font:sans,size:14pt))}
    else{
      let (zh,en)=split-caption(it.body)
      if en==none{
        align(if it.level==1{center}else{left},block(above:if it.level==1{11pt}else{7.5pt},below:if it.level==1{8pt}else{7.5pt},sticky:true,
          text(it,font:sans,size:if it.level==1{22pt}else{15pt},weight:if it.level==1{"bold"}else{"regular"})))
      }else{
        let v0=it.numbering
        let tag=context if v0!=none{numbering(v0,..counter(heading).at(it.location()))}
        align(if it.level==1{center}else{left},block(above:if it.level==1{11pt}else{7.5pt},below:if it.level==1{8pt}else{7.5pt},sticky:true,{
          set par(first-line-indent:0pt,justify:false,leading:if it.level==1{0pt}else{5pt})
          text([#tag #zh],font:sans,size:if it.level==1{22pt}else{15pt},weight:if it.level==1{"bold"}else{"regular"})
          linebreak()
          text([#tag #en],font:latin-serif,size:if it.level==1{22pt}else{15pt},weight:if it.level==1{"bold"}else{"regular"})
        }))
      }
    }
  }
  let body=nodes(slots.body)
  let kw(t,x,sep)=if x.len()>0{v(10pt);strong(t);x.join(sep)}
  let listing(en:false)={
    show outline.entry:it=>{
      let (cn,translated)=split-caption(it.element.body)
      let key=it.element.at("label",default:none)
      let text-en=((<cumt-fixed-refs>,[References]),).find(v=>v.first()==key)
      if (en and key not in (<cumt-fixed-zh-abs>,<cumt-fixed-zh-toc>)) or (not en and key not in (<cumt-fixed-en-abs>,<cumt-fixed-en-toc>)){
        let heading-label=if en and translated!=none{translated}else if en and text-en!=none{text-en.last()}else{cn}
        link(it.element.location(),it.indented(it.prefix(),[
          #text(heading-label,font:if en{latin-serif}else{face},weight:if it.level==1{"bold"}else{"regular"})
          #h(.3em)#box(width:1fr,it.fill)#h(.3em)#context numbering(folio-form(it.element.location()),..counter(page).at(it.element.location()))
        ]))
      }
    }
    outline(title:none,depth:2,indent:2em)
  }
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  set page(..sheet,header:none,footer:folio,footer-descent:7.7mm,numbering:none)
  counter(page).update(1)
  if "abstract" in slots{section([摘　要],toc-key:"zh-abs",{slots.abstract;kw([关键词：],meta.keywords_list,"；")})}
  if "abstract-en" in slots{section([Abstract],toc-key:"en-abs",{slots.at("abstract-en");kw([Keywords: ],meta.keywords_en_list,"; ")})}
  if body.any(root){
    section([目　录],toc-key:"zh-toc",listing(),listed:true)
    section([Contents],toc-key:"en-toc",listing(en:true),listed:true)
  }
  new();set page(header:header,header-ascent:10.4mm)
  counter(page).update(1);[#metadata(none)<cumt-math-body>]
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
      let english=if table-cap{"Table"}else{"Figure"}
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
        let n=h.children.len()
        let repeat=table.cell(colspan:n,inset:0pt,context if here().page()>f.location().page() and f.numbering!=none{
          block(width:100%,inset:(bottom:5pt),cen([续表 #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location())) #f.caption.body],n:10.5pt))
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
  show footnote.entry:set text(font:face,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt)
  let reset()={
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
  }
  let series(items,appendix:false)={
    let n=0
    for x in items{
      if root(x){
        new();reset();n+=1
        if appendix{
          counter(heading).update(n - 1)
          let h=if x.body in ([],[ ]){heading([附录 #numbering("A",n)],numbering:none)}else{heading(x.body,numbering:n=>[附录 #numbering("A",n)],supplement:[节])}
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
    section([参考文献],toc-key:"refs",render-bib(slots.bibliography,size:10.5pt,leading:9.5pt,entry-spacing:0pt))
  }
  if "appendix" in slots{
    let xs=nodes(slots.appendix)
    series(if xs.any(root){xs}else{(heading([]),)+xs},appendix:true)
  }
  if "translation" in slots{section([翻译部分],slots.translation)}
}
