#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let margin=(top:25mm,bottom:25mm,x:27mm)
  let sheet=(paper:"a4",margin:margin)
  let face=latin-serif+zh-serif
  let anonymous=meta.is_blind
  let g(k)=meta.at(k,default:"")
  let p(k)=if anonymous{""}else{g(k)}
  let names=if anonymous{()}else{meta.authors.map(x=>x.name)}
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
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
  let root(x)=x.func()==heading and x.depth==1
  let chapter(..xs)=numbering("1.1.1.1",..xs.pos())
  let cen(c,n:12pt,f:face,w:"regular")=align(center,{
    set par(first-line-indent:0pt,spacing:0pt,leading:6pt,justify:false)
    text([#c],size:n,font:f,weight:w)
  })
  let leaf(c,m:margin)=page(paper:"a4",margin:m,header:none,footer:none,numbering:none,c)
  let new()=pagebreak(weak:true)
  let recto()=new()
  let title(t,c,listed:true)={recto();heading(t,numbering:none,outlined:listed);c}
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(size:12pt,font:face,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  let phd=g("doctoral")==true
  leaf({
    align(right,block({set par(first-line-indent:0pt);[单位代码：10010#linebreak()学　　号：#p("student_id")]}))
    v(11mm);align(center,grid(columns:(23.5mm,auto),column-gutter:12pt,align:center+horizon,image("cover-badge.png",width:23.5mm),cen([北京化工大学],n:40pt,f:zh-kai)))
    v(18pt);cen(if phd{[博士研究生学位论文]}else{[硕士研究生学位论文]},n:38pt,w:"bold")
    v(1fr)
    let rows=(("题　目",meta.title),("专　业",g("major")),("研究生",names.join("、")),("指导教师",p("advisor")))
    align(center,block(width:145mm,grid(columns:(31mm,1fr),row-gutter:16pt,align:left+horizon,
      ..rows.map(((k,b))=>(text(k,size:20pt,weight:"bold"),block(width:100%,stroke:(bottom:1.2pt),inset:(bottom:5pt),cen(b,n:if k=="题　目"{16pt}else{14pt},w:"bold")))).flatten())))
    v(1fr);cen(g("date"),n:14pt)
  },m:(top:21mm,bottom:22mm,x:20mm))
  if not anonymous{
    if g("declaration_pdf")!=""{oni-embed-pdf-pages(g("declaration_pdf"),pages:(1,))}
    else if "declaration" in slots{leaf(slots.declaration)}
    else{leaf({
      set par(leading:8pt,spacing:8pt)
      let rule(w)=box(width:w,baseline:0pt,stroke:(bottom:.4pt))[]
      let sign(who)={v(9pt);align(left,[#who#[]签名：#rule(7em)　日期：#rule(7em)])}
      cen([北京化工大学学位论文原创性声明],n:16pt,f:zh-sans,w:"bold");v(12pt)
      [本人郑重声明：所呈交的学位论文，是本人在导师的指导下，独立进行研究工作所取得的成果。除文中已经注明引用的内容外，本论文不含任何其他个人或集体已经发表或撰写过的作品成果。对本文的研究做出重要贡献的个人和集体，均已在文中以明确方式标明。本人完全意识到本声明的法律结果由本人承担。]
      sign([作者]);v(24pt)
      cen([关于论文使用授权的说明],n:16pt,f:zh-sans,w:"bold");v(12pt)
      [学位论文作者完全了解北京化工大学有关保留和使用学位论文的规定，即：研究生在校攻读学位期间论文工作的知识产权单位属北京化工大学。学校有权保留并向国家有关部门或机构送交论文的复印件和磁盘，允许学位论文被查阅和借阅；学校可以公布学位论文的全部或部分内容，可以允许采用影印、缩印或其它复制手段保存、汇编学位论文。]
      parbreak()
      [□ 论文暂不公开（或保密）注释：本学位论文属于暂不公开（或保密）范围，在#rule(1.5em) 年解密后适用本授权书。]
      parbreak()
      [□ 非暂不公开（或保密）论文注释：本学位论文不属于暂不公开（或保密）范围，适用本授权书。]
      sign([作者]);sign([导师])
    })}
    if "dataset" in slots{leaf({cen([学位论文数据集],n:16pt,f:zh-sans,w:"bold");v(14pt);slots.dataset})}
  }
  let fmt(loc)={
    let mark=query(<buct-body>).at(0,default:none)
    if mark!=none and loc.page()>=mark.location().page(){"1"}else{"I"}
  }
  let pg(loc)=numbering(fmt(loc),..counter(page).at(loc))
  let header=context {
    let h=query(heading.where(level:1)).filter(h=>h.location().page()<=here().page()).at(-1,default:none)
    if h!=none{cen(h.body,n:10.5pt);v(2pt);line(length:100%,stroke:.6pt)}
  }
  set page(..sheet,header:header,header-ascent:5mm,footer-descent:5mm,footer:context {let start=query(<buct-front>).at(0,default:none);if start!=none and here().page()>=start.location().page(){cen(pg(here()),n:10.5pt)}},numbering:none)
  set heading(numbering:chapter)
  show heading: it=>{
    let l=it.level
    set text(font:latin-serif.slice(0, -2) + zh-sans,weight:"bold",size:(16pt,14pt,12pt,12pt).at(l - 1,default:12pt))
    set par(first-line-indent:0pt,leading:4pt,spacing:0pt,justify:false)
    align(if l==1{center}else{left},block(above:if l==1{3pt}else if l==2{24pt}else{12pt},below:if l==1{40pt}else{6pt},sticky:true,it))
  }
  let mark(t)=heading(t,numbering:none,outlined:false)
  let kw(t,k,sep,english:false)=if k.len()>0{
    v(if english{40pt}else{20pt});block({set par(first-line-indent:0pt);text(t,font:latin-serif.slice(0, -2) + zh-sans,weight:"bold");if english{lower(k.join(sep))}else{k.join(sep)}})
  }
  let body=nodes(slots.body)
  new();counter(page).update(1);[#metadata(none)<buct-front>]
  if "abstract" in slots{
    cen(meta.title,n:16pt,f:zh-sans,w:"bold");v(20pt)
    cen([摘　要],n:15pt,f:zh-sans,w:"bold");v(20pt)
    set text(size:14pt);slots.abstract;kw([关键词：],meta.keywords_list,"，")
  }
  if "abstract-en" in slots{
    if "abstract" in slots{recto()}
    cen(block(inset:(x:2.5em),upper(g("title_en"))),n:16pt,f:latin-serif,w:"bold")
    v(60pt);cen([ABSTRACT],n:15pt,f:latin-serif,w:"bold");v(40pt)
    set text(font:latin-serif,lang:"en",size:14pt)
    set par(first-line-indent:(amount:2em,all:true))
    slots.at("abstract-en");kw([KEY WORDS: ],meta.keywords_en_list,", ",english:true)
  }
  if body.any(root){
    let translated=g("toc_en").split("|")
    let appendices=g("appendices_en").split("|")
    let specials=("参考文献":"References","符号和缩略词说明":"Symbols and Abbreviations","致谢":"Acknowledgements",
      "作者攻读学位期间发表的学术论文及科研成果目录":"Publications and Research Achievements","作者和导师简介":"Author and Supervisor",
      "答辩委员会决议":"Defense Committee Resolution")
    let entries(english)={
      show outline.entry: it=>context {
        let named-entries=query(heading).filter(h=>h.numbering!=none and h.outlined and h.level<=4 and h.supplement!=[附录])
        let hh=it.element
        let i=named-entries.position(j=>j.location()==hh.location())
        let app=query(<buct-app>).find(a=>a.location().page()==hh.location().page() and hh.level==1)
        let t=if not english{it.body()}else if app!=none{[Appendix #app.value #appendices.at(app.value - 1,default:"")]}else if i!=none and translated.at(i,default:"")!=""{translated.at(i)}else{specials.at(if hh.body.func()==text{hh.body.text}else{""},default:it.body())}
        link(hh.location(),it.indented(if english and app!=none{none}else{it.prefix()},[
          #text(t,font:if english{latin-serif}else if it.level==1{zh-sans}else{face},size:if it.level==1{14pt}else{12pt})
          #h(.3em)#box(width:1fr,it.fill)#h(.3em)#context pg(hh.location())
        ]))
      }
      outline(title:none,depth:4,indent:1.6em)
    }
    if "abstract" in slots or "abstract-en" in slots{recto()}
    mark([目　录]);entries(false)
    recto();mark([Contents]);entries(true)
  }
  if "symbols" in slots{title([符号和缩略词说明],slots.symbols)}
  if "abstract" in slots or "abstract-en" in slots or body.any(root) or "symbols" in slots{recto()}else{new()}
  counter(page).update(1);[#metadata(none)<buct-body>]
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
      cen([#zh #n#h(.5em)#cn],n:10.5pt,f:face)
      cen([#english #n#h(.5em)#en],n:10.5pt,f:face)
    }}
  }
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table): f=>{
    show figure.caption:set text(font:latin-serif.slice(0, -2) + zh-sans)
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let n=h.children.len()
        let repeat=table.cell(colspan:n,inset:0pt,context if here().page()>f.location().page() and f.numbering!=none{
          cen([表 #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))（续）],n:10.5pt);v(5pt,weak:false)
        })
        table(columns:(1fr,)*n,table.header(repeat,table.hline(stroke:1.2pt),..h.children,table.hline(stroke:.5pt)),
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
  show math.equation.where(block:true): it=>if it.numbering==none{it}else{layout(area=>{
    let part=measure(math.equation(it.body,block:false)).width
    let available=(area.width - part)/2 - 60pt
    block(width:100%,{
      if available>0pt{place(right+horizon,dx:-4.4em,line(length:available,stroke:(paint:black,thickness:.45pt,dash:"dotted")))}
      it
    })
  })}

  show footnote.entry:set text(font:face,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt)
  let reset()={
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
  }
  let series(items,appendix:false)={
    let n=0
    for x in items{
      if root(x){
        if n>0 or appendix{recto()}else{new()}
        reset();n+=1
        if appendix{
          [#metadata(n)<buct-app>]
          counter(heading).update(n - 1)
          let h=if x.body in ([],[ ]){heading([附录#n],numbering:none)}else{heading(x.body,numbering:n=>[附录#n],supplement:[附录])}
          let tag=x.at("label",default:none)
          if tag==none{h}else{[#h#tag]}
          counter(heading).update((n,0))
        }else{x}
      }else{
        let i=calc.max(1,n)
        let f=if appendix{"A-1"}else{"1-1"}
        set heading(numbering:if appendix{(..xs)=>numbering("A.1",..xs.pos())}else{chapter})
        set figure(numbering:k=>numbering(f,i,k))
        set math.equation(numbering:k=>[（#numbering(f,i,k)）])
        x
      }
    }
  }
  series(body)
  if slots.bibliography!=none and slots.bibliography!=[]{
    title([参考文献],render-bib(slots.bibliography,size:10.5pt,leading:9.5pt,entry-spacing:0pt))
  }
  if "appendix" in slots{
    let xs=nodes(slots.appendix)
    if not xs.any(root){series((heading(depth:1,[]),)+xs,appendix:true)}else{series(xs,appendix:true)}
  }
  if not anonymous and "acknowledgements" in slots{title([致谢],slots.acknowledgements)}
  if "publications" in slots or "achievements-blind" in slots{
    title([作者攻读学位期间发表的学术论文及科研成果目录],if anonymous{slots.at("achievements-blind",default:[])}else{slots.publications})
  }
  if not anonymous{
    if "biography" in slots{title([作者和导师简介],slots.biography)}
    if "committee-resolution" in slots{title([答辩委员会决议],slots.at("committee-resolution"))}
  }
}
