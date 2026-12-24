#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let p(k)=if blind{""}else{g(k)}
  let professional=g("profession")==true
  let authors=if blind{()}else{meta.authors.map(a=>a.name)}
  let face=latin-serif+zh-serif
  let sans=latin-sans.slice(0,-2)+zh-sans
  let spec=(paper:"a4",margin:25mm)
  let new()=pagebreak(weak:true)
  let new-chapter()=new()
  let nodes(x)=if x.func()==[].func(){x.children}else{(x,)}
  let is-chapter(x)=x.func()==heading and x.depth==1
  let cen(c,n:12pt,f:face,w:"regular")=align(center,{
    set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
    text([#c],font:f,size:n,weight:w)
  })
  let front(c)=page(..spec,header:none,footer:none,numbering:none,{set par(spacing:0pt);c})
  let blue=rgb("#006ca5")
  let under(x)=block(width:100%,stroke:(bottom:1pt+blue),inset:(bottom:2pt),text([#x],font:sans,size:14pt,fill:blue))
  let rows=(("论文题目",meta.title),("学科专业",g("major")),("研究方向",g("research")),
    ("研究生姓名",authors.join("、")),("学　　号",p("student_id")),("导师姓名",p("advisor")))
  show:oni-academic-defaults
  set document(title:meta.title,author:authors)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),spacing:6pt,leading:6pt,justify:true)
  front({
    set par(first-line-indent:0pt,leading:5pt,justify:false)
    grid(columns:(22mm,1fr,auto),column-gutter:7mm,align:horizon,
      image("crest.jpg",height:19mm),text([图书分类号：#g("classification")],font:sans,size:10.5pt,weight:"bold"),
      text([学校代码：10615],font:sans,size:10.5pt,weight:"bold"))
    v(22mm);align(center,image("wordmark.jpg",height:12mm))
    v(8mm);align(center,image(if professional{"professional.jpg"}else{"academic.jpg"},width:if professional{154mm}else{121mm}))
    v(20mm)
    block(inset:(left:23mm,right:18mm),grid(columns:(35mm,1fr),row-gutter:11pt,align:bottom,
      ..rows.map(((k,v))=>(text(k,font:sans,size:15pt,weight:"bold"),under(v))).flatten()))
    v(1fr);cen([论文完成时间：#p("completed")],n:15pt,f:sans);v(24mm)
  })
  if not blind and g("statement_pdf")!=""{oni-embed-pdf-pages(g("statement_pdf"),pages:(1,))}
  else{front({
    cen([西南石油大学研究生学位论文知识产权声明书及],n:16pt,f:sans,w:"bold")
    cen([学位论文版权使用授权书],n:16pt,f:sans,w:"bold");v(15pt)
    [本人完全了解学校有关保护知识产权的规定，即：研究生在校攻读学位期间论文工作的知识产权单位属于西南石油大学。学校有权保留并向国家有关部门或机构送交论文的复印件和电子版。本人允许论文被查阅和借阅。学校可以将本学位论文的全部或部分内容编入有关数据库进行检索，可以采用影印、缩印或扫描等复制手段保存和汇编本学位论文。同时，本人保证，毕业后结合学位论文研究课题再撰写的文章一律注明作者单位为西南石油大学。]
    parbreak();[本学位论文属于]
    parbreak();[1、保密（　　），在　　年解密后适用本授权书。]
    parbreak();[2、不保密（　　）]
    parbreak();[（请在以上相应括号内打“√”）]
    v(18pt);grid(columns:(1fr,1fr),align:center,
      [学位论文作者签名：], [指导教师签名：], [年　　月　　日],[年　　月　　日])
    v(36pt);cen([西南石油大学研究生学位论文独创性声明],n:16pt,f:sans,w:"bold");v(15pt)
    [本人声明：所呈交的研究生学位论文是本人在导师指导下进行的研究工作及取得的研究成果。据我所知，除了文中特别加以标注和致谢的地方外，本论文不包含其他人已经发表或撰写过的研究成果，也不包含其他人为获得西南石油大学或其它教育机构的学位或证书而使用过的材料。与我一同工作的同志对本研究所做的任何贡献均已在论文中作了明确的说明并表示谢意。]
    v(20pt);align(right,[学位论文作者签名：]);align(right,[年　　月　　日])
  })}
  let chapter(..xs)=if xs.pos().len()==1{[第#(xs.pos().first())章　]}else{numbering("1.1",..xs.pos())}
  set heading(numbering:chapter)
  show heading:it=>{
    let l=it.level;let n=(18pt,15pt,14pt,12pt).at(l - 1,default:12pt)
    let f=if it.body==[Abstract]{latin-serif}else{sans}
    set text(font:f,size:n,weight:"bold")
    set par(first-line-indent:0pt,leading:5pt,justify:false)
    align(if l==1{center}else{left},block(above:if l < 3{24pt}else{12pt},below:if l==1{18pt}else{7pt},sticky:true,it))
  }
  let sec(t,c,list:true)={new();heading(t,numbering:none,outlined:list);c}
  let foot(pattern)=context cen(counter(page).display(pattern),n:9pt,f:latin-serif)
  let label-for(loc)={
    let m=query(<swpu-main>).at(0,default:none)
    if m!=none and loc.page()>=m.location().page(){"1"}else{"I"}
  }
  show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
    #text(it.body(),font:if it.level==1{sans}else{face},size:12pt)
    #h(.25em)#box(width:1fr,it.fill)#h(.25em)#context numbering(label-for(it.element.location()),..counter(page).at(it.element.location()))
  ]))
  set page(..spec,header:none,footer:foot("I"),footer-descent:5mm,numbering:none)
  counter(page).update(1)
  if "abstract" in slots{
    sec([摘　要],{
      slots.abstract
      if meta.keywords_list.len()>0{v(18pt);block({
        set par(first-line-indent:0pt);[#text([关键词：],font:sans,weight:"bold")#meta.keywords_list.join("；")]})}
    },list:false)
  }
  if "abstract-en" in slots{
    sec([Abstract],{
      set text(font:latin-serif,lang:"en");slots.at("abstract-en")
      if meta.keywords_en_list.len()>0{v(18pt);block({
        set par(first-line-indent:0pt);[#strong[Key words: ]#meta.keywords_en_list.join("; ")]})}
    },list:false)
  }
  let body=nodes(slots.body)
  if body.any(is-chapter){
    new();cen([目　录],n:18pt,f:sans,w:"bold");v(18pt)
    outline(title:none,depth:3,indent:2em)
  }
  if "symbols" in slots{sec([物理量名称及符号表],slots.symbols,list:false)}
  new()
  let header=context{
    let kind=if professional{"专业学位"}else{"学术学位"}
    let c=if calc.odd(counter(page).get().first()){[西南石油大学#(kind)硕士研究生学位论文]}else{meta.title}
    cen(c,n:10.5pt);v(1.5pt);line(length:100%,stroke:1.5pt)
  }
  set page(..spec,header:header,header-ascent:6mm,footer:foot("1"),footer-descent:5mm,numbering:none)
  counter(page).update(1);[#metadata(none)<swpu-main>]
  counter(heading).update(0)
  set figure.caption(separator:h(.65em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):f=>{
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let n=h.children.len()
        let r=table.cell(colspan:n,inset:0pt,context if here().page()>f.location().page() and f.numbering!=none{
          block(inset:(bottom:5pt),cen([续表 #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))],n:10.5pt,w:"bold"))
        })
        table(columns:(1fr,)*n,table.header(r,table.hline(stroke:1.2pt),..h.children,table.hline(stroke:.5pt)),..it.children.slice(1),table.hline(stroke:1.2pt))
      }else{it}
    }
    f
  }
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:4pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  set math.equation(supplement:[式],number-align:right)
  show math.equation:set par(leading:0pt)
  show footnote.entry:set text(font:face,size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt)
  let restart()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  let spread(items,app:false)={
    let k=0
    if app and not items.any(is-chapter){new();restart();k=1;heading([附录 A],numbering:none)}
    for x in items{
      if is-chapter(x){
        new-chapter();restart();k+=1
        if app{
          let h=heading([附录 #numbering("A",k)　#x.body],numbering:none)
          let a=x.at("label",default:none)
          if a==none{h}else{[#h#a]}
        }else{x}
      }else{
        let j=calc.max(1,k)
        set figure(numbering:n=>numbering(if app{"A-1"}else{"1-1"},j,n))
        set math.equation(numbering:n=>[(#numbering(if app{"A-1"}else{"1-1"},j,n))])
        x
      }
    }
  }
  spread(body)
  if not blind and "acknowledgements" in slots{sec([致　谢],slots.acknowledgements)}
  if slots.bibliography!=none and slots.bibliography!=[]{sec([参考文献],render-bib(slots.bibliography,size:10.5pt,leading:5pt,entry-spacing:0pt))}
  if "appendix" in slots{
    let xs=nodes(slots.appendix)
    let first=xs.position(is-chapter)
    if first!=none and first>0{
      let intro=xs.slice(0,first)
      if intro.len()>0 and repr(intro.last().func())=="context"{intro.pop()}
      xs=(xs.at(first),)+intro+xs.slice(first+1)
    }
    spread(xs,app:true)
  }
  if not blind and "publications" in slots{sec([攻读硕士学位期间发表的论文及科研成果],slots.publications)}
}
