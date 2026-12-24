#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let blind=meta.is_blind
  let g(k)={let v=meta.at(k,default:"");if v==none{""}else{v}}
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let name=if names.len()==0{""}else{names.join("、")}
  let doctoral=g("doctoral")==true
  let pro=g("professional")==true
  let degree=if doctoral{"博士"}else{"硕士"}
  let title=degree+"学位论文"
  let kind=if pro{"专业型"}else{"学术型"}
  let en=g("title_en")
  let song=latin-serif+zh-serif
  let hei=zh-sans+latin-serif
  let sheet=(paper:"a4",margin:(x:32mm,y:38mm))
  let leaf(body,fill:none,margin:(x:32mm,y:27mm))=page(paper:"a4",margin:margin,header:none,footer:none,numbering:none,fill:fill,{set par(spacing:0pt);body})
  let new()=pagebreak(weak:true)
  let cen(t,n:16pt,f:song,w:"regular")=align(center,{
    set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
    text(t,font:f,size:n,weight:w)
  })
  let under(v,n:12pt,f:song)=block(width:100%,stroke:(bottom:.45pt),inset:(bottom:2pt),{
    set par(first-line-indent:0pt,leading:4pt,justify:false)
    text([#v],size:n,font:f)
  })
  let fields(rows,size:12pt)=align(center,grid(columns:(45mm,76mm),column-gutter:4pt,row-gutter:7pt,align:left+horizon,
    ..rows.map(((k,v))=>(text(k,size:size,font:song,weight:"bold"),under(v,n:size))).flatten()))
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(font:song,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:6pt,spacing:6pt,first-line-indent:(amount:2em,all:true),justify:true)
  let cover-fill=if blind or g("paper_cover")==true{none}else if doctoral{
    if pro{rgb("#315889")}else{rgb("#367059")}
  }else{if pro{rgb("#c3deed")}else{rgb("#cee6bf")}}
  leaf(fill:cover-fill,margin:(x:35mm,y:27mm),{
    set par(first-line-indent:0pt)
    grid(columns:(26mm,39mm,22mm,1fr),column-gutter:2mm,row-gutter:8pt,align:left+horizon,
      [分 类 号],under(g("classification")),[密　级],under(g("secrecy")),
      [U D C],under(g("udc")),[编　号],under(if blind{g("review_id")}else{g("archive_id")}))
    v(.42fr);align(center,image("wordmark.png",width:119mm));v(.48fr)
    cen(title.clusters().join("　"),n:26pt);v(.46fr)
    under(cen(meta.title,n:16pt,w:"bold"))
    if en!=""{v(5pt);under(cen(en,n:15pt,f:latin-serif,w:"bold"))}
    if name!=""{v(10pt);align(center,block(width:62%,under(cen(name,n:14pt,w:"bold"))))}
    v(.63fr)
    fields((..if blind{()}else{(("导　师　姓　名",g("advisor")),)},("专　业　名　称",g("major")),
      ("培　养　类　型",kind),("论文提交日期",g("date"))))
    v(.34fr)
  })
  leaf([])
  leaf({
    cen([南方医科大学#if g("entry_year")!=""{[#g("entry_year")级]}#title],n:16pt,w:"bold")
    v(.8fr)
    cen(meta.title,n:18pt,w:"bold")
    if en!=""{v(7pt);cen(en,n:16pt,f:latin-serif,w:"bold")}
    if not blind and g("funding")!=""{v(11pt);cen([课题来源：#g("funding")],n:12pt)}
    v(.6fr)
    let details=(("专业名称",g("major")),("培养类型",kind),("培养层次",degree+"研究生"))
    fields(if blind{details}else{(("学位申请人",name),("导师姓名",g("advisor")),..details,("所在学院",g("college")),
      ("答辩委员会主席",g("chair")),("答辩委员会成员",g("committee")))})
    v(.8fr);cen([#g("date")　广州],n:12pt);v(.35fr)
  })
  let linked(t,listed:true)=heading(t,numbering:none,outlined:listed)
  let nfmt(..xs)={
    let v=xs.pos()
    if v.len()==1{[第#numbering("一",v.first())章]}else{numbering("1.1",..v)}
  }
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let root(x)=x.func()==heading and x.depth==1
  let mode(loc)={
    let e=query(<smu-en>).at(0,default:none);let b=query(<smu-toc>).at(0,default:none)
    if b!=none and loc.page()>=b.location().page(){"1"}
    else if e!=none and loc.page()>=e.location().page(){"i"}
    else{"I"}
  }
  let footer=context cen(counter(page).display(mode(here())),n:10.5pt,f:latin-serif)
  let header=context {
    let phase=mode(here())
    let p=here().page()
    let z=query(<smu-zh>).at(0,default:none)
    let e=query(<smu-en>).at(0,default:none)
    let start=query(<smu-toc>).at(0,default:none)
    let o=if phase=="I"{z}else if phase=="i"{e}else{start}
    let n=if o==none{1}else{p - o.location().page() + 1}
    let hs=query(<smu-title>).filter(a=>a.location().page()<=p)
    let h=if phase=="I"{[摘　要]}else if phase=="i"{[ABSTRACT]}else{
      hs.at(-1,default:none)
    }
    let t=if calc.odd(n){title}else if phase!="1"{h}else if h==none{[目　录]}else{h.value}
    if start==none or p!=start.location().page(){
      show "南方医科大学": none
      cen(t,n:10.5pt,f:zh-kai);v(1.2pt);line(length:100%,stroke:.45pt)
    }
  }
  set page(..sheet,header:header,header-ascent:4.5mm,footer:footer,footer-descent:3.5mm)
  set heading(numbering:nfmt)
  show heading:it=>{
    let n=it.level
    let title-head=it.numbering==none or n==1
    let s=if title-head{16pt}else if n==2{14pt}else{12pt}
    set text(font:song,size:s,weight:if n==1 or n==2{"bold"}else{"regular"})
    set par(first-line-indent:0pt,spacing:0pt,leading:5pt,justify:false)
    block(width:100%,sticky:true,above:if n==1{12pt}else{5pt},below:if n==1{12pt}else{5pt},{
      [#metadata(it.location())<smu-dst>]
      if n==1{[#metadata(if it.numbering==none{it.body}else{[#numbering(it.numbering,..counter(heading).at(it.location()))　#it.body]})<smu-title>]}
      align(if title-head{center}else{left},it)
    })
  }
  let front(visible,key)={
    show heading:it=>{
      [#metadata(it.location())<smu-dst>]
      cen(visible,n:if key==[ABSTRACT]{14pt}else{15pt},f:if key==[ABSTRACT]{latin-serif}else{song},w:if key==[ABSTRACT]{"bold"}else{"regular"})
    }
    linked(key)
  }
  let kw(label,k,sep,f,n)=if k.len()>0{v(11pt);block({
    set par(first-line-indent:0pt)
    text([#label：],font:f,size:n,weight:"bold");text(k.join(sep),font:f,size:n)
  })}
  if "abstract" in slots{
    counter(page).update(1);[#metadata(none)<smu-zh>]
    cen(meta.title,n:22pt,f:hei,w:"bold");v(8pt)
    if name!=""{cen([#(degree)研究生：#name],n:16pt,w:"bold")}
    if not blind and g("advisor")!=""{cen([指导教师：#g("advisor")],n:16pt,w:"bold")}
    v(12pt);front([摘　要],[摘要]);v(12pt)
    slots.abstract;kw([关键词],meta.keywords_list,"　",song,10.5pt)
  }
  if "abstract-en" in slots{
    new();counter(page).update(1);[#metadata(none)<smu-en>]
    set text(lang:"en",font:latin-serif)
    if en!=""{cen(en,n:22pt,f:latin-serif,w:"bold");v(8pt)}
    if not blind and g("author_en")!=""{cen([Name: #g("author_en")],n:16pt,f:latin-serif)}
    if not blind and g("advisor_en")!=""{cen([Supervisor: #g("advisor_en")],n:16pt,f:latin-serif)}
    v(12pt);front([ABSTRACT],[ABSTRACT]);v(12pt)
    slots.at("abstract-en")
    kw([KEYWORDS],meta.keywords_en_list.map(a=>{
      let chars=a.clusters()
      upper(chars.first(default:""))+chars.slice(calc.min(1,chars.len())).join("")
    }),"；",latin-serif,12pt)
  }
  new();counter(page).update(1);[#metadata(none)<smu-toc>]
  cen([目　录],n:15pt);v(18pt)
  show outline.entry:it=>context {
    let target=it.element.location()
    let anchor=query(<smu-dst>).find(a=>a.value==target)
    let dst=if anchor==none{target}else{anchor.location()}
    let n=it.level;let b=it.body();let p=it.prefix()
    set text(font:if b==[ABSTRACT]{latin-serif}else if n==1{hei}else{song},
      size:if n==1{14pt}else{12pt},weight:if n==1{"bold"}else{"regular"})
    set par(first-line-indent:0pt,spacing:5pt,leading:4pt)
    link(dst,block(width:100%,inset:(left:(n - 1)*12pt),[
      #if p!=none{[#p#h(.35em)]}#b#h(.2em)#box(width:1fr,it.fill)#h(.2em)
      #numbering(mode(dst),..counter(page).at(dst))
    ]))
  }
  outline(title:none,depth:3)
  new()
  set figure.caption(separator:h(.65em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:song,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  let split(c)={let a=[];let b=none;for x in nodes(c){
    if b!=none{b+=x}else if x.func()==text and x.text.contains("｜"){
      let v=x.text.split("｜");a+=text(v.first());b=text(v.slice(1).join("｜"))
    }else{a+=x}
  };(a,b)}
  show figure.caption:it=>{
    let (cn,eng)=split(it.body)
    if eng==none or it.numbering==none{it}else{context {
      let n=it.counter.display(it.numbering)
      let tb=it.kind==table
      cen([#if tb{[表]}else{[图]} #n　#cn],n:10.5pt)
      cen([#if tb{[Table]}else{[Figure]} #n　#eng],n:10.5pt,f:latin-serif)
    }}
  }
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:4pt))
  show table:set text(font:song,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  show table:it=>{
    let h=it.children.at(0,default:none)
    if h!=none and h.func()==table.header and not it.children.any(x=>x.func()==table.hline){
      table(columns:(1fr,)*h.children.len(),table.header(table.hline(stroke:1.3pt),..h.children,table.hline(stroke:.65pt)),
        ..it.children.slice(1),table.hline(stroke:1.3pt))
    }else{it}
  }
  set math.equation(number-align:right,supplement:[式])
  show footnote.entry:set text(font:song,size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt)
  let reset()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  let series(xs,appendix:false)={
    let n=0
    let k=if appendix{xs.position(root)}else{none}
    let prefix=if k!=none and k>0{xs.slice(0,k)}else{()};let anchor=prefix.last(default:none)
    let anchored=anchor!=none and anchor.func()==(context {}).func();if anchored{anchor}
    for a in (if k!=none{xs.slice(k)}else{xs}){
      if root(a){
        new();reset();n+=1
        if appendix{
          let h=linked([附录 #numbering("A",n)　#a.body])
          let lbl=a.at("label",default:none)
          if lbl==none{h}else{[#h#lbl]}
          counter(heading).update((n,0))
          if n==1{for q in (if anchored{prefix.slice(0,-1)}else{prefix}){set figure(numbering:k=>numbering("A-1",1,k));set math.equation(numbering:k=>[(#numbering("A-1",1,k))]);q}}
        }else{a}
      }else{
        let i=calc.max(1,n)
        let f=if appendix{"A-1"}else{"1-1"}
        set figure(numbering:k=>numbering(f,i,k))
        set math.equation(numbering:k=>[(#numbering(f,i,k))])
        a
      }
    }
  }
  counter(heading).update(0);series(nodes(slots.body))
  let section(k,c)={new();linked(k);c}
  if slots.bibliography!=none and slots.bibliography!=[]{
    section([参考文献],render-bib(slots.bibliography,size:10.5pt,leading:4.5pt,entry-spacing:0pt))
  }
  if "appendix" in slots{
    let a=nodes(slots.appendix);series(if a.any(root){a}else{(heading(depth:1,[]),)+a},appendix:true)
  }
  if not blind{
    if "publications" in slots{section([攻读学位期间成果],slots.publications)}
    if "acknowledgements" in slots{section([致　谢],slots.acknowledgements)}
    if g("statement_pdf")!=""{new();oni-embed-pdf-pages(g("statement_pdf"),pages:(1,))}
    else{section([南方医科大学学位论文原创性声明],{
      [本人郑重声明：所呈交的论文是本人在导师的指导下独立进行研究所取得的研究成果。除了文中特别加以标注引用的内容外，本论文不包含任何其他个人或集体已经发表或撰写的成果作品。对本文的研究做出重要贡献的个人和集体，均已在文中以明确方式标明。除与外单位合作项目将予以明确方式规定外，本研究已发表与未发表成果的知识产权均归属南方医科大学。]
      par([本人承诺承担本声明的法律效果。]);v(8pt)
      [作者签名：　　　　　　日期：　　　年　　月　　日]
      v(22pt);cen([学位论文版权使用授权书],w:"bold");v(10pt)
      [本学位论文作者完全了解学校有关保留、使用学位论文的规定，同意学校保留并向国家有关部门或机构送交论文的复印件和电子版，允许论文被查阅和借阅。本人授权南方医科大学可以将本学位论文的全部或部分内容编入有关数据库进行检索，可以采用影印、缩印或扫描等复制手段保存和汇编本学位论文。]
      v(9pt);[本学位论文属于（请在以下相应方框内打“√”）：]
      par([1、保密□，在　　　年解密后适用本授权书。]);par([2、不保密□。]);v(8pt)
      par([作者签名：　　　　　　日期：　　　年　　月　　日])
      par([导师签名：　　　　　　日期：　　　年　　月　　日])
    })}
  }
}
