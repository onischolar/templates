#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k,d:"")=meta.at(k,default:d)
  let blind=g("is_blind",d:false)
  let names=if blind{()}else{g("authors",d:()).map(a=>a.name)}
  let face=latin-serif.slice(0,-2)+zh-sans
  let song=latin-serif.slice(0,-2)+zh-serif
  let margin=(inside:30mm,outside:25mm,top:25mm,bottom:25mm)
  let no-indent(x)=block({set par(first-line-indent:0pt);x})
  let cent(x,size:16pt,weight:"bold",font:face)=align(center,no-indent(text(x,size:size,weight:weight,font:font)))
  let space()=v(18pt)
  let color(k)={
    let s=g(k)
    if s.match(regex("^#[a-fA-F0-9]{6}$"))!=none{rgb(s)}else{none}
  }
  let leaf(x,fill:none,m:margin)=page(paper:"a4",flipped:true,margin:m,header:none,footer:none,numbering:none,fill:fill,{set par(spacing:0pt);x})
  let next()=pagebreak(weak:true)
  let verso()=leaf([],fill:color("back_color"))
  let new-spread()={
    [#metadata(none)<cczu-recto-tail>]
    pagebreak(weak:true,to:"odd")
    [#metadata(none)<cczu-recto-start>]
  }
  let recto-blank(p)=(
    query(<cczu-recto-tail>).any(e=>e.location().page()==p - 1) and
    query(<cczu-recto-start>).any(e=>e.location().page()==p + 1) and
    not query(<cczu-recto-start>).any(e=>e.location().page()==p)
  )
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:24pt,all:true),justify:true,leading:6pt,spacing:6pt)
  show super:e=>{show "〔":[［];show "〕":[］];e}
  show link:l=>{show "〔":[［];show "〕":[］];l}
  show regex("常[ 　]*州[ 　]*大[ 　]*学"):x=>if blind{[]}else{x}
  let cover()={
    let val(x)=block(width:100%,stroke:(bottom:.5pt),inset:(bottom:2pt),cent(x,size:18pt,weight:"regular",font:song))
    let track=g("track",d:"环境设计")
    let palette=("环境设计":rgb("#009800"),"视觉传达设计":rgb("#f0bd00"),"产品设计":rgb("#613c90"),"数字媒体艺术":rgb("#1457a0"),"园林":rgb("#14babd"))
    grid(columns:(1fr,1fr),align:(left+bottom,right+bottom),
      if not blind{image("assets/college.png",alt:"常州大学美术与设计学院中英文院名及标志",width:72mm)}else{box(height:17mm)},
      if not blind{box(width:37mm,fill:palette.at(track,default:rgb("#009800")),radius:(top-left:7pt),inset:(y:2pt),align(center,text(track,fill:white,weight:"bold")))}else{[]})
    line(length:100%,stroke:.35pt+rgb("#bfc4c7"))
    align(right,text([#(if g("year")!=""{[#g("year")届]})本科毕业设计报告书],size:24pt))
    v(1fr)
    cent(meta.title,size:22pt)
    v(1fr)
    grid(columns:(auto,1fr,auto,1fr,auto,1fr),column-gutter:6pt,align:left+horizon,
      text([学生：],font:song,size:18pt),val(names.join("、")),
      text([班级：],font:song,size:18pt),val(if blind{[]}else{g("major_class")}),
      text([指导老师：],font:song,size:18pt),val(if blind{[]}else{g("supervisor")}))
  }
  leaf(cover(),m:(left:42mm,right:26mm,top:23mm,bottom:26mm))
  let date()=if blind{[]}else{g("date")}
  let sign(x)=align(right,block(width:47%,{set par(first-line-indent:0pt);x}))
  let declarations()={
    cent([独 创 性 声 明],size:12pt);space()
    [本人声明所呈交的毕业设计是本人在导师指导下进行的设计实践及取得的研究成果。尽我所知，除了设计中特别加以说明和致谢的地方外，设计中不包含其他人已经发表的研究成果，也不包含本人为获得常州大学或其它教育机构的学位或证书而使用过的材料。与我一同设计的同志对本研究所做的任何贡献均已在设计中作了明确的说明并表示谢意。]
    space();sign(grid(columns:(1fr,1fr),[],[签名：],[ ],[日期：#date()]))
    v(1fr)
    cent([关于设计作品使用授权的说明],size:12pt);space()
    [本毕业设计作者完全了解常州大学有关保留、使用毕业设计的规定：常州大学有权保留并向国家有关部门或机构送交设计作品的复印件和光盘，允许设计被查阅和借阅，可以将毕业设计的全部或部分内容编入有关出版物进行出版，可以采用影印、缩印或扫描等复制手段保存、汇编毕业设计，并且本人电子文档的内容和纸质设计报告册的内容相一致。]
    par([保密的毕业设计作品在解密后也遵守此规定。]);space()
    sign(grid(columns:(1fr,1fr),[签名：],[指导老师签名：],[],[日期：#date()]))
  }
  if not blind{leaf(declarations())}else{verso()}
  if g("title_leaf",d:false) and not blind{leaf({v(1fr);cent(meta.title,size:22pt);v(1fr)});verso()}
  let abstract(x,eng:false)={
    if eng{set text(font:latin-serif,lang:"en");cent([ABSTRACT],font:latin-serif)}else{cent([摘　　要])}
    space()
    {set text(font:if eng{latin-serif}else{face},lang:if eng{"en"}else{"zh"});x}
    let keys=if eng{g("keywords_en_list",d:())}else{g("keywords_list",d:())}
    if keys.len()>0{space();no-indent(text([#strong(if eng{[Keywords]}else{[关键词]})#(if eng{": "}else{"："})#keys.join(if eng{"; "}else{"；"})],font:if eng{latin-serif}else{face}))}
  }
  if "abstract" in slots or "abstract-en" in slots{
    leaf(if "abstract" in slots{abstract(slots.abstract)})
    leaf(if "abstract-en" in slots{abstract(slots.at("abstract-en"),eng:true)})
  }
  let kids(c)=if c.func()==[].func(){c.children}else{(c,)}
  let num(..x)={
    let a=x.pos();let n=a.last()
    if a.len()==1{[第 #n 章]}else if a.len() < 4{a.map(str).join(".")}
    else if a.len()==4{numbering("（1）",n)}else{numbering("①",n)}
  }
  let toc-num(h)=if h.numbering!=none{numbering(h.numbering,..counter(heading).at(h.location()))}
  let folio(l)=counter(page).at(l).first()
  let label(k)=if k.numbering==none{k.body}else{[#toc-num(k) #k.body]}
  if kids(slots.body).any(x=>x.func()==heading) or "abstract" in slots or "abstract-en" in slots{
    leaf({
      cent([目　　录]);space()
      context{
        let rows=query(heading).filter(h=>h.outlined and h.level <= 2)
        let split=int(calc.ceil(rows.len()/2))
        let column(list)=list.map(hd=>block(above:if hd.level==1{4pt}else{6pt},below:0pt,
          link(hd.location(),pad(left:(hd.level - 1)*12pt,no-indent({
            set text(size:if hd.level==1{14pt}else{12pt})
            box(label(hd));h(3pt);box(width:1fr,repeat[.]);h(3pt);text(str(folio(hd.location())),size:12pt)
          }))))).join()
        grid(columns:(1fr,1fr),column-gutter:14mm,column(rows.slice(0,split)),column(rows.slice(split)))
      }
    })
    verso()
  }
  let foot()=context if not recto-blank(here().page()){
    cent(str(folio(here())),size:12pt,weight:"regular")
  }
  set page(paper:"a4",flipped:true,margin:margin,numbering:none,header:none,footer:foot(),footer-descent:2mm)
  counter(page).update(1)
  counter(heading).update(0)
  set heading(numbering:num)
  show heading:h=>{
    let size=if h.level==1{16pt}else if h.level==2{14pt}else{12pt}
    block(width:100%,above:9pt,below:9pt,sticky:true,pad(left:if h.level >= 4{24pt}else{0pt},no-indent(text(context label(h),size:size,weight:if h.level <= 3{"bold"}else{"regular"}))))
  }
  show heading.where(numbering:none):h=>cent(h.body)
  let appendix-title=heading([附　　录],numbering:none)
  let level1=heading.where(level:1)
  let divider(x)=page(paper:"a4",flipped:true,margin:margin,footer:foot(),fill:color("chapter_color"),{
    v(1fr);cent(x,size:21pt);v(1fr)
  })
  let number(sel,n)=context{
    let all=query(sel)
    let ref=all.at(n - 1,default:none)
    if ref==none{n}else{
      let chapter(l)={
        let heads=query(level1).filter(k=>k.location().page()<=l.page() and k.numbering!=none)
        if heads.len()==0{1}else{counter(heading).at(heads.last().location()).first()}
      }
      let c=chapter(ref.location())
      [#(c)-#(all.slice(0,calc.min(n,all.len())).filter(x=>chapter(x.location())==c).len())]
    }
  }
  let fs=figure.where(kind:image)
  let ts=figure.where(kind:table)
  show figure.where(kind:image):set figure(supplement:[图],numbering:n=>number(fs,n))
  show figure.where(kind:table):set figure(supplement:[表],numbering:n=>number(ts,n))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:8pt,weight:"regular",top-edge:1em,bottom-edge:0pt)
  show figure.caption:set par(first-line-indent:0pt,leading:0pt)
  set figure.caption(separator:h(1em))
  set figure(gap:6pt)
  show table:set text(font:face,size:8pt)
  set table(stroke:.5pt,inset:(x:3pt,y:3pt),align:center+horizon)
  show footnote.entry:set text(font:face,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt)
  let es=math.equation.where(block:true)
  set math.equation(numbering:n=>[(#number(es,n))],number-align:right)
  let once=true
  for b in kids(slots.body){
    if b.func()==heading and b.depth==1{
      if not once{
        new-spread()
        divider(b.body)
        verso()
        new-spread()
      }
      once=false
    }
    b
  }
  if slots.bibliography!=none{
    next()
    block(breakable:false,width:100%,{
      [#heading([参考文献],numbering:none)<cczu-back>]
      space()
      render-bib(slots.bibliography,size:12pt,leading:6pt)
    })
  }
  if not blind and "acknowledgements" in slots{
    next()
    block(breakable:false,width:100%,{[#heading([致　　谢],numbering:none)<cczu-back>];space();slots.acknowledgements})
  }
  if "appendix" in slots{
    next()
    block(breakable:false,width:100%,{
      [#appendix-title<cczu-back>];space()
      show heading:set heading(outlined:false,numbering:none)
      show table:set text(font:face,size:12pt)
      show table.cell.where(x:4):c=>if blind and c.y!=0{hide(c)}else{c}
      slots.appendix
    })
  }
}
