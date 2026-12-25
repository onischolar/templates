#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let preserve-heading(old, new) = {
    let tag = if old == none { none } else { old.at("label", default: none) }
    if tag == none { new } else { [#new#tag] }
  }

  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let p(k)=if blind{""}else{g(k)}
  let authors=if blind{()}else{meta.authors.map(a=>a.name)}
  let phd=g("doctoral")==true
  let pro=g("professional")==true
  let degree=if phd{"博士"}else{"硕士"}
  let title=degree+"学位论文"
  let degree-en=if phd{"Doctor"}else{"Master"}
  let blind-name(s)=if blind{"XXX"}else{s}
  let face=(..latin-serif,..zh-serif)
  let boldface=(..latin-serif,..zh-sans)
  let dims=(paper:"a4",margin:25mm)
  let fmt(c,n:12pt,f:face,w:"regular")=text(c,font:f,size:n,weight:w)
  let centered(c,n:16pt,f:boldface,w:"bold")=align(center,block({
    set par(first-line-indent:0pt,justify:false,leading:5pt);fmt(c,n:n,f:f,w:w)
  }))
  let new()=pagebreak(weak:true)
  let leaf(body)=page(..dims,header:none,footer:none,numbering:none,{set par(spacing:0pt);body})
  let pdf(k)=oni-embed-pdf-pages(p(k),pages:(1,))
  let ch(c)=c.func()==heading and c.depth==1
  let node(c)=if c.func()==[].func(){c.children}else{(c,)}
  let bs=node(slots.body)
  let notation(..n)={
    let z=n.pos()
    if z.len()==1{[第#z.first()章]}else{numbering("1.1",..z)}
  }
  show:oni-academic-defaults
  set document(title:meta.title,author:authors)
  set text(size:12pt,font:face,top-edge:1em,bottom-edge:0pt)
  set par(leading:6pt,first-line-indent:(amount:2em,all:true),spacing:6pt,justify:true)
  set heading(numbering:notation)
  show heading:x=>{
    let d=x.level
    let n=(16pt,14pt,12pt).at(d - 1,default:12pt)
    let head=if x.numbering==none{x.body}else{context [#counter(heading).display(x.numbering)#h(.25em)#x.body]}
    set par(first-line-indent:0pt,leading:0pt,spacing:0pt,justify:false)
    let gap=n * .5
    block(width:100%,sticky:true,above:gap,below:gap,align(if d==1{center}else{left},fmt(head,n:n,f:boldface,w:if d>3{"regular"}else{"bold"})))
  }
  let sec(t,shown:none,source:none)=preserve-heading(source,if shown==none{heading(t,numbering:none)}else{heading(t,numbering:none,supplement:shown)})
  let centered-normal(c,n:14pt,f:face)=centered(c,n:n,f:f,w:"regular")
  let lines(k)=g(k).split("\n").filter(x=>x!="")
  let authors-cn=if blind{"XXX"}else{authors.join("、")}
  let author-en=blind-name(g("author_en"))
  let sign(t)=[#t#h(26mm)日期：#h(9mm)年#h(6mm)月#h(6mm)日]
  if not blind and g("spine")==true{
    return leaf(align(center+horizon,rotate(90deg,reflow:true,fmt([#meta.title #h(1em)#authors-cn #h(1em)中国石油大学],n:14pt,f:boldface,w:"bold"))))
  }
  if p("cover_pdf")!=""{pdf("cover_pdf")}else{
    leaf({
      set par(first-line-indent:0pt,leading:7pt,justify:false)
      fmt([中图分类号：#g("classification")],f:boldface,w:"bold");linebreak()
      fmt([单位代码：10425],f:boldface,w:"bold");linebreak()
      fmt([学    号：#g("student_id")],f:boldface,w:"bold")
      v(39mm)
      centered([#degree.clusters().at(0) #degree.clusters().at(1) 学 位 论 文],n:48pt)
      centered(if phd{[Doctoral Dissertation of China University of Petroleum]}else{[Master Degree Thesis of China University of Petroleum]},n:14pt,f:latin-sans)
      if pro{centered([（ 专业学位 ）],n:18pt)}
      v(17mm);centered([#meta.title],n:18pt)
      if g("title_en")!=""{v(2mm);centered([#g("title_en")],n:18pt,f:latin-serif)}
      v(14mm)
      align(center,block(width:117mm,{
        set par(leading:12pt)
        for (k,t) in (("学科专业",g("major")),("研究方向",g("research")),("作者姓名",authors-cn),("指导教师",blind-name(g("advisor")))){
          block(width:100%,fmt([#k： #text(t,font:(..latin-serif,..zh-kai),weight:"bold")],n:15pt))
        }
      }))
      v(1fr);centered-normal([#g("date_cn")],n:15pt);v(9mm)
    })
  }
  if p("english_cover_pdf")!=""{pdf("english_cover_pdf")}else{
    leaf({
      set text(font:latin-serif,lang:"en");set par(first-line-indent:0pt,justify:false,leading:7pt)
      v(25mm);centered([#g("title_en")],n:18pt,f:latin-serif)
      v(14mm);centered-normal([A Thesis Submitted for the Degree of #degree-en],n:14pt,f:latin-serif)
      v(17mm)
      align(center,block(width:125mm,{
        block(fmt([Candidate: #author-en],n:15pt,f:latin-serif,w:"bold"),below:10pt)
        block(fmt([Supervisor: #blind-name(g("advisor_en"))],n:15pt,f:latin-serif,w:"bold"))
      }))
      v(1fr)
      if g("school_en")!=""{centered-normal(g("school_en"),n:15pt,f:latin-serif)}
      centered-normal([China University of Petroleum (East China)],n:15pt,f:latin-serif)
      centered-normal(g("date_en"),n:15pt,f:latin-serif);v(18mm)
    })
  }
  if not blind{
    leaf({
      v(22pt);centered([学位论文答辩委员会]);v(17pt)
      set par(first-line-indent:0pt,justify:false,leading:9pt)
      let rr=if lines("committee").len()==0{("主席|||","委员|||","委员|||","委员|||","委员|||")}else{lines("committee")}
      table(columns:(25mm,1fr,1fr,1.7fr),align:center+horizon,inset:(x:4pt,y:7pt),stroke:.5pt,
        [答辩时间],table.cell(colspan:3,g("defense_date")),[答辩地点],table.cell(colspan:3,g("defense_place")),
        table.cell(colspan:4,[答辩委员会组成]),[组成],[姓名],[职称],[工作单位],
        ..rr.map(x=>{let a=x.split("|");range(4).map(i=>a.at(i,default:""))}).flatten())
    })
    if p("declaration_pdf")!=""{pdf("declaration_pdf")}else{
      leaf({
        set par(spacing:6pt)
        v(24pt);centered([关于学位论文的独创性声明]);v(13pt)
        par([本人郑重声明：所呈交的论文是本人在指导教师指导下独立进行研究工作所取得的成果，论文中有关资料和数据是实事求是的。尽我所知，除文中已经加以标注和致谢外，本论文不包含其他人已经发表或撰写的研究成果，也不包含本人或他人为获得中国石油大学（华东）或其它教育机构的学位或学历证书而使用过的材料。与我一同工作的同志对研究所做的任何贡献均已在论文中作出了明确的说明。])
        par([若有不实之处，本人愿意承担相关法律责任。]);v(18pt);par(sign([学位论文作者签名：]))
        v(31pt);centered([学位论文使用授权书]);v(13pt)
        par([本学位论文作者完全了解中国石油大学（华东）有关保留、使用学位论文的规定，同意学校保留并向国家有关部门或机构送交学位论文的复印件和电子版，允许本学位论文被查阅和借阅。本人授权中国石油大学（华东）可以将本学位论文的全部或部分内容编入有关数据库进行检索，可以采用复印、缩印、扫描或其它手段保存和汇编本学位论文。（保密的学位论文在解密后适用本授权书）])
        v(18pt);par(sign([学位论文作者签名：]));v(12pt);par(sign([指导教师签名：　　]))
      })
    }
  }
  let front(t)=heading(t,numbering:none,supplement:[upc-front])
  show heading.where(supplement:[upc-front]):x=>box(width:0pt,height:0pt)
  let in-main(l)={let v=query(<upc-body>).at(0,default:none);v!=none and l.page()>=v.location().page()}
  let header=context{
    let p=here()
    let old=query(heading.where(level:1)).filter(x=>x.location().page()<=p.page()).at(-1,default:none)
    let start=query(<upc-body>).first(default:none)
    if start!=none and p.page()>=start.location().page(){
      set par(first-line-indent:0pt,leading:0pt,spacing:0pt,justify:false)
      align(center,fmt(if calc.odd(p.page() - start.location().page() + 1){[中国石油大学（华东）#(if pro{"专业"}else{"学术"})#title]}else if old!=none{
        if old.numbering==none{old.body}else{[#numbering(old.numbering,..counter(heading).at(old.location())) #old.body]}
      }else{[]},n:9pt))
      v(2pt);line(length:100%,stroke:.55pt)
    }
  }
  let folio(f)=context align(center,fmt(numbering(f,..counter(page).get()),n:10.5pt,f:latin-serif))
  set page(..dims,header:none,footer:folio("i"),footer-descent:10mm,numbering:none)
  counter(page).update(1)
  if "abstract" in slots{
    front([摘要]);block(width:100%,above:8pt,below:8pt,centered([摘    要]));slots.abstract
    if meta.keywords_list.len()>0{par([#strong([关键词：])#meta.keywords_list.join("；")])}
    new()
  }
  if "abstract-en" in slots{
    front([Abstract]);set text(font:latin-serif,lang:"en")
    block(width:100%,above:8pt,below:8pt,centered([Abstract],f:latin-serif));slots.at("abstract-en")
    if meta.keywords_en_list.len()>0{par([#strong([Key words:]) #meta.keywords_en_list.join("; ")])}
    new()
  }
  if bs.any(ch){
    centered([目    录]);v(8pt)
    show outline.entry:it=>{
      let pos=it.element.location()
      link(pos,it.indented(it.prefix(),[
        #it.body()#h(.25em)#box(width:1fr,it.fill)#h(.25em)
        #context numbering(if in-main(pos){"1"}else{"i"},..counter(page).at(pos))
      ]))
    }
    set text(size:12pt)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
    outline(title:none,depth:3,indent:2em)
  }
  new()
  set page(..dims,header:header,header-ascent:10mm,footer:folio("1"),footer-descent:10mm,numbering:none)
  counter(page).update(1);[#metadata(none)<upc-body>]
  show footnote.entry:set text(size:10.5pt)
  set footnote(numbering:n=>context{
    let entries=query(footnote)
    let at=entries.at(n - 1,default:none)
    let first=if at!=none{entries.position(e=>e.location().page()==at.location().page())}else{0}
    let i=n - if first==none{0}else{first}
    if i<=20{str.from-unicode(0x2460 + i - 1)}else{str(i)}
  })
  set figure(gap:5.5pt)
  set figure.caption(separator:h(.65em))
  show figure.caption:set text(font:face,size:10.5pt,weight:"bold")
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set math.equation(supplement:[式],number-align:right)
  set table(stroke:none,align:center+horizon,inset:(x:2.5pt,y:(8mm - 10.5pt) / 2))
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:3pt,justify:false)
  let by(k)=figure.where(kind:k)
  let read(k,i)=g(k).split("\n").at(i - 1,default:"")
  let series(kind,fg)=query(by(kind)).position(x=>x.location()==fg.location()) + 1
  let caption-no(k,fg)=if fg.numbering!=none{numbering(fg.numbering,..counter(by(k)).at(fg.location()))}
  let notes(k,i)={
    set par(first-line-indent:0pt,leading:3pt)
    for (j,t) in read(k+"_notes",i).split("|").enumerate(){if t!=""{block(above:3pt,fmt([注#(j + 1)：#t],n:10.5pt))}}
  }
  let translated(f,txt,word)=context if f.numbering!=none and txt!=[]{
    if f.kind==table{[#metadata((loc:f.location(),body:txt))<upc-table-english>]}
    centered([#word #caption-no(f.kind,f)#h(.5em)#txt],n:10.5pt,f:latin-serif)
  }
  show figure.where(kind:image):fg=>context{
    let i=series(image,fg)
    let en=read("figures_en",i)
    show block.where(above:.35em):it=>if it.body.func()==align{it}else if en==""{translated(fg,it.body,"Figure")}
    show grid:it=>{show block.where(above:.35em):ex=>block(above:4pt,ex.body);it}
    align(center,block({fg;if en!=""{translated(fg,en,"Figure")};v(5pt)}));notes("figure",i)
  }
  show figure.where(kind:table):fg=>context{
    let i=series(table,fg)
    let en=read("tables_en",i)
    let nu=caption-no(table,fg)
    let extra=if fg.body.func()==[].func(){fg.body.children.last(default:[])}else{[]}
    show figure.caption.where(position:top):c=>{
      c
      {show block.where(above:.35em):it=>if it.body.func()!=align and en==""{translated(fg,it.body,"Table")};extra}
      if en!=""{translated(fg,en,"Table")}
    }
    show block.where(above:.35em):it=>if it.body.func()==align{it}
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let n=h.children.len()
        let cont=table.cell(colspan:n,inset:0pt,context if here().page()>fg.location().page() and fg.numbering!=none{
          block(inset:(bottom:5pt),{
          centered([表#nu #fg.caption.body（续）],n:10.5pt,f:face)
          let english=query(<upc-table-english>).find(x=>x.value.loc==fg.location())
          if english!=none{centered([Table #nu #english.value.body (continued)],n:10.5pt,f:latin-serif)}
          })
        })
        table(columns:(1fr,)*n,table.header(cont,table.hline(stroke:1.5pt),..h.children,table.hline(stroke:.5pt)),
          ..it.children.slice(1),table.hline(stroke:1.5pt))
      }else{it}
    }
    fg;notes("table",i)
  }
  let indexes(x)=x.enumerate().filter(((_,e))=>ch(e)).map(((i,_))=>i)
  let group(s,prefix)={
    for k in (image,table){counter(by(k)).update(0)}
    counter(math.equation.where(block:true)).update(0)
    let n(i)=prefix+"-"+str(i)
    show figure.where(kind:image):set figure(numbering:n)
    show figure.where(kind:table):set figure(numbering:n)
    set math.equation(numbering:i=>"("+n(i)+")")
    for x in s{x}
  }
  let i=indexes(bs)
  if i.len()==0{group(bs,"1")}
  else{
    for x in bs.slice(0,i.first()){x}
    for (v,k) in i.enumerate(){if v>0{new()};group(bs.slice(k,i.at(v + 1,default:bs.len())),str(v + 1))}
  }
  if slots.bibliography!=none and slots.bibliography!=[]{
    new();sec([参考文献]);render-bib(slots.bibliography,size:12pt,leading:6pt,entry-spacing:6pt)
  }
  if "appendix" in slots{
    let s=node(slots.appendix);let i=indexes(s)
    if i.len()==0{new();sec([附录A]);group(s,"A")}
    else{
      for (v,k) in i.enumerate(){
        new();let n=numbering("A",v + 1)
        let intro=if v==0{s.slice(0,k)}else{()}
        if intro.len()>0 and repr(intro.last().func())=="context"{let anchor=intro.pop();anchor}
        sec([附录#n#h(1em)#s.at(k).body],source:s.at(k))
        counter(heading).update((v + 1,0))
        set heading(numbering:(..z)=>numbering("A.1",..z.pos()))
        group(intro+s.slice(k + 1,i.at(v + 1,default:s.len())),n)
      }
    }
  }

  let results=if blind{slots.at("publications-blind",default:none)}else{slots.at("publications",default:none)}
  if results not in (none,[]){
    new();sec([攻读#degree 学位期间取得的研究成果])
    set par(hanging-indent:2em,first-line-indent:0pt,leading:6pt,spacing:6pt)
    results
  }
  if not blind and "acknowledgements" in slots{new();sec([致    谢]);slots.acknowledgements}
  if not blind and g("biography")!=""{new();sec([作者简介]);g("biography")}
}
