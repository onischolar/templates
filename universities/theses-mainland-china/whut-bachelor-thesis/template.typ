#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors.map(x=>x.name)}
  let face=zh-serif+latin-serif
  let en=latin-serif+zh-serif
  let sans=zh-sans+latin-sans
  let sheet=(paper:"a4",margin:(left:25mm,right:20mm,top:25mm,bottom:20mm))
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let top-heading(x)=x.func()==heading and {let lv=x.fields().at("level",default:auto);if lv==auto{x.fields().at("depth",default:1)==1}else{lv==1}}
  let body=nodes(slots.body)
  let new()=pagebreak(weak:true)
  let cen(c,size:18pt,font:sans,weight:"regular")=align(center,block({
    set par(first-line-indent:0pt,leading:5pt,justify:false)
    text(c,size:size,font:font,weight:weight)
  }))
  let leaf(c)=page(..sheet,header:none,footer:none,numbering:none,{set par(spacing:0pt);c})
  let folio(n)=context cen(counter(page).display(n),size:10.5pt,font:latin-serif)
  show:oni-academic-defaults
  set document(title:meta.title,author:authors)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  leaf({
    v(32mm)
    cen([武汉理工大学毕业设计（论文）],size:26pt,font:face,weight:"bold")
    v(23mm)
    cen(meta.title,size:22pt)
    v(1fr)
    let vals=(("学　院：",if blind{""}else{g("school")}),("专业班级：",if blind{""}else{g("program_class")}),
      ("学生姓名：",authors.join("、")),("指导教师：",if blind{""}else{g("advisor")}))
    align(center,block(width:120mm,{
      set text(font:face,size:16pt,weight:"bold")
      set par(first-line-indent:0pt,leading:5pt,justify:false)
      grid(columns:(34mm,1fr),column-gutter:5pt,row-gutter:12pt,align:left+horizon,
        ..vals.map(((k,v))=>(k,block(width:100%,stroke:(bottom:.45pt),
          inset:(bottom:4pt),align(center,v)))).flatten())
    }))
    v(33mm)
  })
  if not blind and g("statement_pdf")!=""{oni-embed-pdf-pages(g("statement_pdf"),pages:(1,))}
  else if not blind{
    leaf({
      v(7mm);cen([学位论文原创性声明]);v(12pt)
      par([本人郑重声明：所呈交的论文是本人在导师的指导下独立进行研究所取得的研究成果。除了文中特别加以标注引用的内容外，本论文不包括任何其他个人或集体已经发表或撰写的成果作品。本人完全意识到本声明的法律后果由本人承担。])
      v(19pt);align(center,block(width:55mm,[作者签名：] + linebreak() + [年　　月　　日]))
      v(34pt);cen([学位论文版权使用授权书]);v(12pt)
      par([本学位论文作者完全了解学校有关保障、使用学位论文的规定，同意学校保留并向有关学位论文管理部门或机构送交论文的复印件和电子版，允许论文被查阅和借阅。本人授权省级优秀学士学位论文评选机构将本学位论文的全部或部分内容编入有关数据库进行检索，可以采用影印、缩印或扫描等复制手段保存和汇编本学位论文。])
      let secret=g("classified")==true
      let check(on)=box(width:9pt,height:9pt,stroke:.5pt,align(center+horizon,if on{[✓]}else{[]}))
      par([本学位论文属于 1、保密#check(secret)，在 #g("declass_year") 年解密后适用本授权书。])
      par([　　　　　　　2、不保密#check(not secret)。])
      v(16pt)
      align(right,block(width:84mm,[作者签名：　　　　年　月　日] + linebreak() + [导师签名：　　　　年　月　日]))
    })
  }
  let hno(..xs)={
    let a=xs.pos()
    if a.len()==1{[第 #a.first() 章#h(.5em)]}else{numbering("1.1",..a)}
  }
  set heading(numbering:hno)
  show heading:it=>{
    let n=it.level
    set text(font:sans,size:(18pt,16pt,14pt,12pt).at(n - 1,default:12pt))
    set par(first-line-indent:0pt,leading:6pt,justify:false)
    align(if n==1{center}else{left},block(above:10pt,below:10pt,sticky:true,it))
  }
  let section(name,c,visible:true)={new();heading(name,numbering:none,outlined:visible);c}
  let keywords(k,vals,font:face,caption-font:sans)=if vals.len()>0{
    v(12pt);par(first-line-indent:0pt,[#text(k,font:caption-font,size:14pt,weight:"bold")#text(vals.join("；"),font:font)])
  }
  if "abstract" in slots or "abstract-en" in slots{
    set page(..sheet,margin:(left:25mm,right:20mm,top:25mm,bottom:29mm),header:none,footer:folio("I"),footer-descent:1.3mm)
    counter(page).update(1)
    if "abstract" in slots{cen([摘　要]);v(10pt);slots.abstract;keywords([关键词：],meta.keywords_list)}
    if "abstract-en" in slots{
      new();set text(font:en,lang:"en")
      cen([Abstract],font:en,weight:"bold");v(10pt);slots.at("abstract-en")
      keywords([Key Words: ],meta.keywords_en_list,font:en,caption-font:en)
    }
    new()
  }
  set page(..sheet,header:none,footer:none,numbering:none)
  if body.any(top-heading){
    show outline.entry:it=>link(it.element.location(),it.indented(text(it.prefix(),font:en),[
      #set text(font:en,size:12pt)
      #it.body()#h(.3em)#box(width:1fr,it.fill)#h(.3em)#it.page()
    ]))
    section([目　录],outline(title:none,depth:3,indent:2em),visible:false)
  }
  new()
  set page(..sheet,margin:(left:25mm,right:20mm,top:34mm,bottom:29mm),
    header:cen([武汉理工大学本科毕业设计（论文）],size:10.5pt,font:face),
    header-ascent:8mm,footer:folio("1"),footer-descent:1.3mm)
  counter(page).update(1)
  set footnote(numbering:k=>{
    let glyph="①②③④⑤⑥⑦⑧⑨⑩⑪⑫⑬⑭⑮⑯⑰⑱⑲⑳".clusters()
    if k<=glyph.len(){glyph.at(k - 1)}else{str(k)}
  })
  show footnote.entry:set text(font:face,size:10.5pt)
  show footnote.entry:set par(leading:4pt,first-line-indent:0pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set align(center)
  show figure.caption:set text(size:12pt,font:face)
  show figure.caption:set par(leading:4pt,first-line-indent:0pt,justify:false)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:image): it => align(center, block(width:90%, it))
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set table(stroke:none,align:center+horizon,inset:(x:3pt,y:4pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show figure.where(kind:table):f=>{
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let n=h.children.len()
        let continued=table.cell(colspan:n,inset:0pt,context if here().page()>f.location().page() and f.numbering!=none{
          block(above:0pt,below:0pt,inset:(bottom:6pt),cen([表 #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location())) #f.caption.body（续）],size:12pt,font:face))
        })
        table(columns:(1fr,)*n,table.header(continued,table.hline(stroke:1pt),..h.children,table.hline(stroke:.5pt)),
          ..it.children.slice(1),table.hline(stroke:1pt))
      }else{it}
    }
    f
  }
  set math.equation(supplement:[式],number-align:right)
  let chapters(items,appendix:false)={
    let i=0
    let first=if appendix{items.position(top-heading)}else{none}
    for (idx,x) in items.enumerate(){
      if first!=none and idx < first{continue}
      if top-heading(x){
        new();i+=1
        counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
        if appendix{
          let prefix=if idx==first{items.slice(0,idx)}else{()}
          if prefix.len()>0 and repr(prefix.last().func())=="context"{prefix.pop()}
          let h=heading([附录 #numbering("A",i)#h(.5em)#text(size:0pt)[ ]#x.body],numbering:none)
          let a=x.at("label",default:none)
          if a==none{h}else{[#h#a]}
          counter(heading).update((i,0))
          {let k=numbering("A",i);set figure(numbering:m=>k+str(m));set math.equation(numbering:m=>"（"+k+str(m)+"）");prefix.join()}
        }else{x}
      }else{
        let n=calc.max(1,i)
        let k=if appendix{numbering("A",n)}else{str(n)+"-"}
        let sub=(..nums)=>{
          let nums=nums.pos()
          [附 #numbering("A1.1",..nums)]
        }
        set heading(numbering:if appendix{sub}else{hno})
        set figure(numbering:m=>k+str(m))
        set math.equation(numbering:m=>"（"+k+str(m)+"）")
        x
      }
    }
  }
  chapters(body)
  if slots.bibliography!=none and slots.bibliography!=[]{
    section([参考文献],render-bib(slots.bibliography,size:10.5pt,leading:9.5pt,entry-spacing:0pt))
  }
  if "appendix" in slots{
    let xs=nodes(slots.appendix)
    chapters(if xs.any(top-heading){xs}else{(heading([]),)+xs},appendix:true)
  }
  if not blind and "acknowledgements" in slots{section([致谢],slots.acknowledgements)}
}
