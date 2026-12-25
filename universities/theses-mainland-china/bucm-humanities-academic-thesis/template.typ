#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let preserve-heading(old, new) = {
    let tag = if old == none { none } else { old.at("label", default: none) }
    if tag == none { new } else { [#new#tag] }
  }

  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let phd=g("doctoral")==true
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let face=latin-serif+zh-serif
  let paper=(paper:"a4",binding:left,margin:if blind{(x:25mm,top:30mm,bottom:20mm)}else{(inside:30mm,outside:20mm,top:30mm,bottom:20mm)})
  let cen(c,n:18pt,w:"bold")=align(center,{
    set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
    text([#c],font:face,size:n,weight:w)
  })
  let new()=pagebreak(weak:true)
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let numbering-cn(..ns)={
    let p=ns.pos();let i=p.last()
    if p.len()==1{[第 #i 章]}
    else if p.len()==2{[第 #i 节]}
    else{numbering(("一、","（一）","1.","（1）","①").at(p.len() - 3,default:"1."),i)}
  }
  let circles="①②③④⑤⑥⑦⑧⑨⑩⑪⑫⑬⑭⑮⑯⑰⑱⑲⑳".clusters()
  set footnote(numbering:i=>context {
    let previous=query(footnote)
    let fn=previous.at(i - 1,default:none)
    let n=if fn!=none{previous.slice(0,i).filter(x=>x.location().page()==fn.location().page()).len()}else{1}
    circles.at(n - 1,default:str(n))
  })
  show footnote.entry:set text(font:face,size:9pt)
  show footnote.entry:set par(leading:2pt,first-line-indent:0pt)
  set footnote.entry(separator:line(length:25%,stroke:.5pt))
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:0pt,justify:true)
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
    let fields=if not blind and g("coadvisor")!=""{fields+(("导师组成员：",g("coadvisor")),)}else{fields}
    grid(columns:(7em,1fr),row-gutter:9pt,
      ..fields.map(((k,v))=>(text(k,weight:"bold"),[#v])).flatten())
    v(1fr);cen(g("submit_date"),n:14pt,w:"regular");v(10mm)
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
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  set heading(numbering:numbering-cn)
  show heading: it=>{
    let l=it.level
    set text(font:face,weight:if l<=3{"bold"}else{"regular"},size:if l==1{22pt}else if l==2{14pt}else{12pt})
    set par(first-line-indent:0pt,leading:4pt,spacing:0pt,justify:false)
    align(if l<=2{center}else{left},block(above:6pt,below:6pt,sticky:true,it))
  }
  let sec(t,c,listed:true,source:none)={new();preserve-heading(source,heading(t,numbering:none,outlined:listed));c}
  let kw(t,x,sep)=if x.len()>0{v(12pt);block({set par(first-line-indent:0pt);[#strong(t)#x.join(sep)]})}
  set page(..paper,header:none,footer:none,numbering:none)
  if "abstract" in slots{sec([摘　要],{slots.abstract;kw([关键词：],meta.keywords_list,"；")},listed:false)}
  if "abstract-en" in slots{sec([ABSTRACT],{set text(font:latin-serif,lang:"en");slots.at("abstract-en");kw([KEYWORDS: ],meta.keywords_en_list,", ")},listed:false)}
  let items=nodes(slots.body)
  if items.any(x=>x.func()==heading){
    sec([目　录],outline(title:none,depth:3,indent:2em),listed:false)
  }
  new()
  set page(..paper,header:{cen(meta.title,n:9pt,w:"regular");v(3pt);line(length:100%,stroke:.5pt)},header-ascent:5mm,
    footer:context cen(counter(page).display("1"),n:10.5pt,w:"regular"),footer-descent:10mm,numbering:none)
  counter(page).update(1)
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table): f=>{
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let n=h.children.len()
        let repeat=table.cell(colspan:n,inset:0pt,context if here().page()>f.location().page() and f.numbering!=none{block(width:100%,inset:(bottom:5pt),{
          cen([表 #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location())) #f.caption.body（续）],n:10.5pt,w:"regular")
        })})
        table(columns:(1fr,)*n,table.header(repeat,table.hline(stroke:1pt),..h.children,
          table.hline(stroke:.5pt)),..it.children.slice(1),table.hline(stroke:1pt))
      }else{it}
    }
    f
  }
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:4pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  set math.equation(numbering:"(1)",number-align:right)
  show math.equation:set par(leading:0pt)
  let intro-number(..xs)={
    let p=xs.pos()
    if p.len()==2{numbering("一、",p.last())}
    else if p.len()==3{numbering("（一）",p.last())}
    else{numbering("1.",p.last())}
  }
  if "introduction" in slots{
    let intro-content=slots.introduction
    let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let intro-titled=intro-nodes.any(c=>c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1)))
    if intro-titled {
      new()
      set heading(numbering:intro-number,outlined:false)
      show heading.where(level:2):it=>block(inset:(left:2em),above:6pt,below:6pt,sticky:true,it)
      for item in intro-nodes{
        if item.func()==heading and item.depth==1{{set heading(numbering:none,outlined:true);item}}else{item}
      }
    }else{
      sec([引　言],{
        set heading(numbering:intro-number,outlined:false)
        show heading.where(level:2):it=>block(inset:(left:2em),above:6pt,below:6pt,sticky:true,it)
        intro-content
      })
    }
    counter(heading).update(0)
  }
  let chapter-just-started=false
  for x in items{
    if x.func()==heading{
      if x.depth==1 or (x.depth==2 and not chapter-just-started){new()}
      chapter-just-started=x.depth==1
    }else if x.func()!=parbreak and x.func()!=(context []).func() and x not in ([],[ ]){chapter-just-started=false}
    if x.func()==heading and x.depth==1 and (x.body==[结语] or x.body==[结论]){
      preserve-heading(x,heading([结　语],numbering:none))
    }else{x}
  }
  if "conclusion" in slots{sec([结　语],slots.conclusion)}
  let bib=slots.bib_entries
  if slots.at("bibliography",default:none) not in (none,[]) or "further-reading" in slots{
    sec([参考文献],{
      (slots.at("bib_manual", default: none))
      let groups=(("专著",("book",)),("期刊论文",("article-journal","article-magazine","article-newspaper")),
       ("学位论文与会议论文",("thesis","paper-conference")),("其他文献",()))
      let group-index=0
      let item-index=0
      for (group,kinds) in groups{
        let rest=groups.slice(0,3).map(g=>g.last()).flatten()
        let entries=bib.filter(e=>if kinds.len()>0{e.type in kinds}else{e.type not in rest})
        if entries.len()>0{
          group-index+=1
          block(strong([#numbering("一、",group-index)#group]))
          for e in entries{
            item-index+=1
            let b=if e.type=="book"{
              show regex("([12][0-9]{3}): [0-9]+([–—~-][0-9]+)?\\."): it=>it.text.replace(regex(":.*"),".")
              e.body
            }else{e.body}
            let target=e.target
            if target==none{par([#sym.bracket.l#item-index#sym.bracket.r #b])}
            else{[#par([#sym.bracket.l#item-index#sym.bracket.r #b])#label(target)]}
          }
        }
      }
      if "further-reading" in slots{
        block(strong([#numbering("一、",group-index + 1)补充文献]))
        show enum: it=>{
          for (j,v) in it.children.enumerate(){par([#sym.bracket.l#(item-index + j + 1)#sym.bracket.r #v.body])}
        }
        show list: it=>{
          for (j,v) in it.children.enumerate(){par([#sym.bracket.l#(item-index + j + 1)#sym.bracket.r #v.body])}
        }
        slots.at("further-reading")
      }
    })
  }
  if not blind and "acknowledgements" in slots{sec([致　谢],slots.acknowledgements)}
  if "appendix" in slots{
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set figure(numbering:i=>[附 #i])
    set math.equation(numbering:i=>[（附#i）])
    let xs=nodes(slots.appendix)
    let sections=xs.filter(x=>x.func()==heading and x.depth==1)
    if sections.len()==0{sec([附　录],slots.appendix)}
    else{
      let i=0;let k=xs.position(x=>x.func()==heading and x.depth==1)
      if k>0{let prefix=xs.slice(0,k);let mark=prefix.enumerate().filter(((_,x))=>x.func()==(context []).func()).map(x=>x.first()).last(default:none);let anchor=if mark==none{()}else{(prefix.at(mark),)};let intro=if mark==none{prefix}else{prefix.slice(0,mark)+prefix.slice(mark+1)};xs=anchor+(xs.at(k),)+intro+xs.slice(k+1)}
      for x in xs{
        if x.func()==heading and x.depth==1{
          i+=1
          sec([附录 #i　#x.body],[],source:x)
        }else{x}
      }
    }
  }
  if "publications" in slots or "achievements-blind" in slots{
    sec([在学期间主要研究成果],if blind{slots.at("achievements-blind",default:[])}else{slots.publications})
  }
}
