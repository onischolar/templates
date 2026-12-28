#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  // Preserve a manuscript heading label when applying the required heading layout.
  let labelled-heading(old, replacement) = {
    let tag = old.at("label", default: none)
    if tag == none { replacement } else { [#replacement#tag] }
  }

  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let phd=g("doctoral")==true
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let face=latin-serif+zh-serif
  let paper=(paper:"a4",binding:left,margin:if blind{(x:25mm,top:30mm,bottom:20mm)}else{(inside:30mm,outside:20mm,top:30mm,bottom:20mm)})
  let cen(c,n:18pt,w:"bold")=align(center,{
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    text([#c],font:face,size:n,weight:w)
  })
  let new()=pagebreak(weak:true)
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let numbering-cn(..ns)={
    let p=ns.pos();let i=p.last()
    if p.len()==1{[第 #i 章#h(.5em)]}
    else if p.len()==2{[第 #i 节#h(.5em)]}
    else if g("heading_style")=="chinese"{numbering(("一、","（一）","1.","（1）","①").at(p.len() - 3,default:"1."),i)}
    else{numbering("1.1",..p.slice(2))}
  }
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:9pt,spacing:9pt,justify:true)
  let leaf(c)=page(..paper,header:none,footer:none,numbering:none,c)
  if not blind and g("archive_cover_pdf")!=""{oni-embed-pdf-pages(g("archive_cover_pdf"),pages:(1,))}
  else{leaf({
    if not blind{align(right,image("badge.png",width:22mm));v(12pt);align(center,image("name.png",width:81mm))}
    else{v(34mm)}
    v(16pt);cen(if phd{"博士学位论文"}else{"硕士学位论文"},n:26pt)
    v(10pt);cen(if phd{"THESIS OF DOCTOR’S DEGREE"}else{"THESIS OF MASTER’S DEGREE"},n:12pt,w:"regular")
    v(1fr)
    set par(first-line-indent:0pt,justify:false,leading:5pt)
    let fields=(("题目：",meta.title),("专　　业：",g("major")),("研究方向：",g("research")),("学位类型：","学术型"),
      ("姓　　名：",names.join("、")),("导　　师：",if blind{""}else{g("advisor")}))
    let fields=if not blind and g("coadvisor")!=""{fields+(("联合指导教师：",g("coadvisor")),)}else{fields}
    grid(columns:(7em,1fr),row-gutter:9pt,
      ..fields.map(((k,v))=>(text(k,weight:"bold"),[#v])).flatten())
    v(1fr);cen(if blind{""}else{g("submit_date")},n:14pt,w:"regular");v(10mm)
  })}
  if not blind{
    if g("statement_pdf")!=""{oni-embed-pdf-pages(g("statement_pdf"),pages:(1,))}
    else{leaf({
      cen([独 创 性 声 明],n:16pt);v(14pt)
      [本人声明所呈交的论文是我个人在导师指导下进行的研究工作及取得的研究成果。尽我所知，除了文中特别加以标注和致谢的地方，论文中不包含其他人已经发表或撰写过的研究成果，也不包含为获得北京中医药大学或其他教育机构的学位或证书而使用过的材料。与我一同工作的同志对本研究所做的任何贡献均已在论文中作了明确说明并表示了谢意。如有违反学术道德和学术诚信的行为，一切后果及法律责任均由本人承担。]
      [本人保证，在毕业离开北京中医药大学后，发表或使用本学位论文及其相关工作成果时，将以北京中医药大学为第一署名单位，否则愿意按有关法律规定接受处罚并承担法律责任。]
      v(14pt);[学位论文作者签名：　　　　　签字日期：　　年　月　日]
      v(24pt);cen([学位论文版权使用授权书],n:16pt);v(14pt)
      [学位论文作者完全了解北京中医药大学有关保留、使用学位论文的规定，即：学校有权保留送交论文的复印件和磁盘，允许论文被查阅和借阅，可以采用影印、缩印或其他复制手段保存论文。本人授权北京中医药大学将本人学位论文的全部或部分内容编入有关数据库进行检索，并允许提交学位论文出版。]
      v(8pt);[□公开#linebreak()□延期网上公开（至　　年　月　日）#linebreak()□保密（至　　年　月　日）]
      v(14pt);[学位论文作者签名：　　　　　　　导师签名：]
      v(8pt);[签字日期：　　年　月　日　　　　签字日期：　　年　月　日]
    })}
  }
  set par(first-line-indent:(amount:2em,all:true),leading:9pt,spacing:9pt,justify:true)
  set heading(numbering:numbering-cn)
  show heading: it=>{
    let l=it.level
    set text(font:face,weight:if l<=3{"bold"}else{"regular"},size:if l==1{18pt}else if l==2{14pt}else{12pt})
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    align(if l<=2{center}else{left},block(above:6pt,below:6pt,sticky:true,it))
  }
  let sec(t,c,listed:true)={new();heading(t,numbering:none,outlined:listed);c}
  let kw(t,x,sep)=if x.len()>0{v(12pt);block({set par(first-line-indent:0pt);[#strong(t)#x.join(sep)]})}
  set page(..paper,header:none,footer:none,numbering:none)

  let items=nodes(slots.body)
  if items.any(x=>x.func()==heading){
    sec([目　录],outline(title:none,depth:3,indent:2em),listed:false)
  }
  set page(..paper,header:{cen(meta.title,n:9pt,w:"regular");v(3pt);line(length:100%,stroke:.5pt)},header-ascent:10mm,
    footer:context cen(counter(page).display("1"),n:10.5pt,w:"regular"),footer-descent:10mm,numbering:"1")
  counter(page).update(1)
  if "abstract" in slots{sec([摘　要],{slots.abstract;kw([关键词：],meta.keywords_list,"；")})}
  if "abstract-en" in slots{sec([ABSTRACT],{set text(font:latin-serif,lang:"en");slots.at("abstract-en");kw([KEYWORDS: ],meta.keywords_en_list,", ")})}
  if "symbols" in slots{sec([符号说明],slots.symbols)}
  if "literature-review" in slots{
    sec([文献综述],{
      let parts=nodes(slots.at("literature-review"))
      let count=parts.filter(c=>c.func()==heading and c.at("depth",default:1)==1).len()
      for c in parts{
        if c.func()==heading {
          let depth=c.at("depth",default:1)
          let h=heading(c.body,level:depth+1,outlined:depth==1 and count>1,numbering:none)
          let tag=c.at("label",default:none)
          if tag==none{h}else{[#h#tag]}
        }else{c}
      }
      if "literature-review-bibliography" in slots{
        v(21pt);block({set par(first-line-indent:0pt);strong([参考文献：]);linebreak();slots.at("literature-review-bibliography")})
      }
    })
  }
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table): f=>{
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let n=it.columns.len()
        let repeat=table.cell(colspan:n,inset:0pt,context if here().page()>f.location().page() and f.numbering!=none{
          cen([表 #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location())) #f.caption.body（续）],n:10.5pt,w:"regular");v(4pt)
        })
        table(columns:it.columns,align:it.align,table.header(repeat,table.hline(stroke:1pt),..h.children,
          table.hline(stroke:.5pt)),..it.children.slice(1),table.hline(stroke:1pt))
      }else{it}
    }
    f
  }
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:4pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(numbering:"(1)",number-align:right)
  
  if "foreword" in slots{sec([前　言],slots.foreword)}
  else if "introduction" in slots{let intro-content=slots.introduction
    let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let intro-titled=intro-nodes.any(c=>c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1)))
    if intro-titled{new();for item in intro-nodes{
        if item.func()==heading and item.depth==1{{set heading(numbering:none);item}}else{item}
      }}else{sec([前　言],intro-content)}}
  counter(heading).update(0)
  let section-seen=false
  for x in items{
    if x.func()==heading{
      let depth=x.at("depth",default:1)
      if depth==1{new();section-seen=false}
      else if depth==2{
        if section-seen{new()}
        section-seen=true
      }
    }
    if x.func()==heading and x.at("depth",default:1)==1 and (x.body==[结语] or x.body==[结论]){
      heading([结　语],numbering:none)
    }else{x}
  }
  if "conclusion" in slots{sec([结　语],slots.conclusion)}
  if slots.bibliography != none and slots.bibliography != []{
    sec([参考文献],render-bib(slots.bibliography,size:12pt,leading:9pt,entry-spacing:9pt))
  }
  if not blind and "acknowledgements" in slots{sec([致　谢],slots.acknowledgements)}
  if "appendix" in slots{
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set heading(numbering:"1.1")
    set figure(numbering:i=>[附 #i])
    set math.equation(numbering:i=>[（附#i）])
    let original=nodes(slots.appendix)
    let first=original.position(x=>x.func()==heading and x.at("depth",default:1)==1)
    let xs=if first==none {original}else{
      let prefix=original.slice(0,first)
      let anchor=prefix.last(default:none)
      let anchored=anchor!=none and anchor.func()==(context {}).func()
      (if anchored{(anchor,)}else{()})+(original.at(first),)+(if anchored{prefix.slice(0,-1)}else{prefix})+original.slice(first+1)
    }
    let sections=xs.filter(x=>x.func()==heading and x.at("depth",default:1)==1)
    if sections.len()==0{sec([附　录],slots.appendix)}
    else{
      let i=0
      for x in xs{
        if x.func()==heading and x.at("depth",default:1)==1{
          i+=1
          new()
          counter(heading).update(i - 1)
          labelled-heading(x,heading(x.body,numbering:n=>[附录 #n],outlined:true,supplement:[节]))
          counter(heading).update((i,0))
        }else{x}
      }
    }
  }
  if not blind and "publications" in slots{
    sec([在学期间主要研究成果],slots.publications)
  }
}
