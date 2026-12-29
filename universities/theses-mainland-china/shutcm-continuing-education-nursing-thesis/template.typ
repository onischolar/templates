#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let nrs=true
  let q(k)=meta.at(k,default:"")
  let hide=meta.is_blind
  let p(k)=if hide{""}else{q(k)}
  let names=if hide{()}else{meta.authors.map(a=>a.name)}
  let face=zh-serif
  let hei=zh-sans
  let sheet=(paper:"a4",margin:(top:27mm,bottom:23mm,left:if nrs{30mm}else{32mm},right:if nrs{25mm}else{32mm}))
  let leaf(c)=page(..sheet,header:none,footer:none,numbering:none,{set par(spacing:0pt);c})
  let next()=pagebreak(weak:true)
  let cen(c,n:12pt,font:face,w:"regular")=align(center,{
    set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:0pt)
    text(c,font:font,size:n,weight:w)
  })
  let root(x)=x.func()==heading and x.depth==1
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let numbered(..xs)={
    let ns=xs.pos()
    let n=ns.last()
    if not nrs{return [#numbering("1.1",..ns)#h(.6em)]}
    let cn=numbering("一",n)
    (([#cn、],[(#cn)],[#n.],[（#n）],[#n）]).at(ns.len() - 1,default:[#n]) + h(.5em))
  }
  show: oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(font:face,size:if nrs{10.5pt}else{12pt},top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:if nrs{9pt}else{11.5pt},spacing:if nrs{9pt}else{11.5pt})
  if not hide and q("cover_pdf")!=""{oni-embed-pdf-pages(q("cover_pdf"),pages:(1,))}
  else{leaf({
    set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:0pt)
    let font=if nrs{face}else{zh-kai}
    if not hide{text(if nrs{"上海中医药大学继续教育学院"}else{"上海中医药大学中药学院"},font:font,size:10.5pt)}
    v(10pt)
    text(if nrs{[#q("year") 年护理学专业论文报告]}else{[#q("year") 年理学学士学位论文]},font:font,size:10.5pt)
    v(1fr)
    cen(meta.title,n:22pt,font:if nrs{face}else{hei},w:"bold")
    v(7pt);cen(q("title_en"),n:22pt,font:latin-serif,w:if nrs{"regular"}else{"bold"})
    v(1fr)
    let rows=((([姓　　名：],names.join("、")),([学　　号：],p("student_id")),([班　　级：],p("cohort"))) +
      (if nrs{(([工作单位：],p("unit")),([指导教师：],p("advisor")))}
       else{(([指导教师姓名：],p("advisor")),([指导教师职称：],p("advisor_rank")))}) + (([类　　别：],"继续教育"),))
    align(if nrs{left}else{center},block(width:if nrs{92%}else{65%},inset:(left:if nrs{11mm}else{0pt}),text(size:if nrs{16pt}else{14pt},
      grid(columns:(if nrs{6.6em}else{7.5em},1fr),row-gutter:if nrs{20pt}else{15pt},align:left+horizon,
        ..rows.map(((k,v))=>(text(k),text(v))).flatten()))))
    v(15pt);cen(q("date"),n:if nrs{16pt}else{10.5pt});v(82pt)
  })}
  if nrs and not hide{
    if q("declaration_pdf")!=""{oni-embed-pdf-pages(q("declaration_pdf"),pages:(1,))}
    else{leaf({
      set text(size:12pt)
      set par(leading:19pt,spacing:0pt)
      cen([独创性声明],w:"bold")
      v(12pt)
      [本人郑重声明：所呈交的论文是我个人在导师及指导小组成员指导下进行的研究工作，整个研究工作本着实事求是的科学态度，除了文中特别加以标注和致谢的地方外，论文中不包含其他人已经发表或撰写过的研究成果。与我一同工作的同志对本研究所做的任何贡献均已在论文中作了明确的说明并表示谢意。本人同时遵守上海中医药大学有关知识产权保护的相关规定，并承担相应法律责任。]
      if p("funding")!=""{parbreak();[本研究的经费来源于：#p("funding")]}
      v(12pt);[论文作者签名：　　　　　　　　　签字日期：　　年　　月　　日]
      v(48pt);cen([论文版权使用授权声明],w:"bold");v(12pt)
      [本人完全了解上海中医药大学有关保留、使用论文的规定，即：学校有权保留送交论文的复印件和电子版，允许论文被查阅和借阅，可以采用影印、缩印或其他复制手段保存论文。本人授权上海中医药大学可将本论文的全部或部分内容编入中国知网相关数据库进行检索。（保密的学位论文在解密后适用本授权书）]
      v(12pt);[论文作者签名：　　　　　　　　　指导老师签名：]
      parbreak();[签字日期：　　年　　月　　日　　签字日期：　　年　　月　　日]
    })}
  }
  let running()=block(width:100%,{
    set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:0pt)
    let row=text(size:9pt,grid(columns:(if hide{0pt}else{34%},1fr),gutter:7pt,align:top,
      if hide{[]}else{[上海中医药大学学士学位论文]},align(right,meta.title)))
    stack(dir:ttb,spacing:2pt,row,line(length:100%,stroke:.5pt))
  })
  let folio(k)=context align(right,text(size:9pt,font:latin-serif,counter(page).display(k)))
  let mark(t)= [#metadata(t)<shutcm-front>]
  let front-page(loc)=query(<shutcm-front>).filter(x=>x.location().page()<=loc.page()).rev().first(default:none)
  let display-front(loc)={
    let z=front-page(loc)
    if z!=none and z.value!=none{"I"}else{"1"}
  }
  let sty=if nrs{10.5pt}else{12pt}
  let show-tit(c,en:false,above:20pt,below:28pt)={
    v(above,weak:false)
    block(width:100%,above:0pt,below:below,sticky:true,cen(c,n:15pt,font:if en{latin-serif}else{hei},w:if en and nrs{"regular"}else{"bold"}))
  }
  let front(t,c,en:false)={
    next()
    mark(t)
    let h=heading(t,numbering:none)
    show heading:it=>show-tit(if en{[Abstract]}else{it.body},en:en,above:if nrs and en{60pt}else if nrs{0pt}else{22pt},below:38pt)
    h;c
  }
  let keywords(tag,ks,s)=if ks.len()>0{
    v(if nrs{22pt}else{24pt})
    block({set par(first-line-indent:0pt);strong(tag);ks.join(s)})
  }
  let body=nodes(slots.body)
  set heading(numbering:numbered)
  show heading:it=>{
    let level=it.level
    if it.numbering==none{show-tit(it.body,above:if nrs{12pt}else{22pt},below:if nrs{12pt}else{30pt})}
    else{
      set text(font:if nrs or level==1{hei}else{face},size:if nrs or level>=3{12pt}else{14pt},weight:"bold")
      set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:0pt)
      align(left,block(above:if nrs{9pt}else if level==1{0pt}else{23pt},
        below:if nrs{5pt}else if level==1{30pt}else{20pt},sticky:true,it))
    }
  }
  if "abstract" in slots or "abstract-en" in slots or body.any(root) or not nrs and "symbols" in slots{
    set page(paper:"a4",margin:(top:27mm,bottom:23mm,left:30mm,right:25mm),
      header:if nrs{none}else{running()},header-ascent:2.5mm,footer:none,numbering:none)
    show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
      #text(it.body(),weight:if it.level==1{"bold"}else{"regular"})
      #box(width:1fr,it.fill)
      #context numbering(display-front(it.element.location()),..counter(page).at(it.element.location()))
    ]))
    cen([目　录],n:if nrs{15pt}else{16pt},font:hei,w:"bold")
    v(if nrs{17pt}else{48pt})
    set text(size:sty)
    set par(first-line-indent:0pt,leading:if nrs{6pt}else{12pt},spacing:if nrs{3pt}else{5pt})
    outline(title:none,depth:if nrs{2}else{3},indent:1em)
    next()
  }
  if "abstract" in slots or "abstract-en" in slots or not nrs and "symbols" in slots{
    set page(..sheet,header:running(),header-ascent:7mm,footer:folio("I"),footer-descent:if nrs{1mm}else{0mm},numbering:none)
    counter(page).update(1)
    if "abstract" in slots{front([摘　要],{slots.abstract;keywords([关键词：],meta.keywords_list,"；")})}
    if "abstract-en" in slots{
      set text(font:latin-serif,lang:"en")
      front([ABSTRACT],{
        slots.at("abstract-en");keywords(if nrs{[Keywords: ]}else{[Key words: ]},meta.keywords_en_list,if nrs{"; "}else{", "})
      },en:true)
    }
    if not nrs and "symbols" in slots{front([中英文缩略语对照表],slots.symbols)}
    next()
  }
  let has-note(x)=if x==none{false}else if x.func()==footnote{true}else if x.has("children"){x.children.any(has-note)}else if x.has("body") and x.func() not in (text,raw){has-note(x.body)}else{false}
  let reserve=if has-note(slots.body) or has-note(slots.at("appendix",default:none)){12pt}else{0pt}
  set page(..sheet,margin:sheet.margin+(bottom:23mm+reserve),header:running(),header-ascent:7mm,footer:folio("1"),footer-descent:(if nrs{1mm}else{0mm})+reserve,numbering:none)
  counter(page).update(1);mark(none);counter(heading).update(0)
  set figure.caption(separator:h(.6em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:0pt)
  show figure.caption:it=>{
    let cn=[];let en=none
    for x in nodes(it.body){
      if en!=none{en+=x}
      else if x.func()==text and x.text.contains("｜"){
        let t=x.text.split("｜")
        cn+=text(t.first());en=text(t.slice(1).join("｜"))
      }else{cn+=x}
    }
    if en==none or it.numbering==none{it}
    else{context{
      let n=it.counter.display(it.numbering)
      let tbl=it.kind==table
      let z=cen([#if tbl{[表]}else{[图]} #n#h(.5em)#cn],n:10.5pt)
      let e=cen([#if tbl{[Tab.]}else{[Fig.]}#n#h(.5em)#en],n:10.5pt,font:latin-serif)
      if nrs or tbl{z;e}else{e;z}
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
          block(width:100%,inset:(bottom:5pt),cen([续表 #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))],n:10.5pt))
        })
        table(columns:(1fr,)*n,
          table.header(repeat,table.hline(stroke:1pt),..h.children,table.hline(stroke:.6pt)),
          ..it.children.slice(1),table.hline(stroke:1pt))
      }else{it}
    }
    f
  }
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:4pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  set math.equation(supplement:[式],number-align:right)
  show footnote.entry:set text(font:face,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt)
  let opt(t,c,new:true)={
    if new{next()}
    heading(t,numbering:none);c
  }
  let notes=nrs and q("endnotes")==true
  let nc=counter("shutcm-endnote")
  set footnote(numbering:if nrs{k=>[\[#k\]]}else{"1"})
  set footnote.entry(separator: none, clearance: 0pt, gap: 0pt) if notes
  show footnote.entry:x=>if notes{[]}else{x}
  show footnote:x=>if not notes{x}else{
    nc.step()
    context{
      let n=nc.get().first()
      [#metadata((n,x.body))<shutcm-note>]
      link(label("shutcm-note-"+str(n)),super([\[#n\]]))
    }
  }
  let series(items,appendix:false)={
    let ch=0
    for x in items{
      if root(x){
        if not nrs and ch>0{next()}
        ch+=1
        if not nrs{
          counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
        }
        if appendix{
          let h=heading(x.body,numbering:none,outlined:false)
          let label=x.at("label",default:none);if label==none{h}else{[#h#label]}
        }else{if not nrs{v(22pt,weak:false)};x}
      }else{
        let i=calc.max(ch,1)
        let num=if nrs{"1"}else if appendix{"A.1"}else{"1.1"}
        set figure(numbering:k=>if nrs{numbering(num,k)}else{numbering(num,i,k)})
        set math.equation(numbering:k=>if nrs{[(#k)]}else{[(#numbering(num,i,k))]})
        x
      }
    }
  }
  series(body)
  if notes{context{
    let qs=query(<shutcm-note>)
    if qs.len()>0{opt([注释],for r in qs{
      let (n,b)=r.value
      [#metadata(n)#label("shutcm-note-"+str(n))]
      block({set par(first-line-indent:0pt);link(r.location(),[\[#n\]]);h(.5em);b})
    },new:false)}
  }}
  if slots.bibliography!=none and slots.bibliography!=[]{
    opt([参考文献],render-bib(slots.bibliography,size:sty,leading:if nrs{5pt}else{11.5pt},
      entry-spacing:0pt),new:not nrs)
  }
  if "appendix" in slots{opt([附录],series(nodes(slots.appendix),appendix:true))}
  if not hide and "acknowledgements" in slots{opt([致谢],slots.acknowledgements)}
}
