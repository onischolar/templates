#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let face=latin-serif+zh-serif
  let sheet=(paper:"a4",margin:(top:20mm,bottom:20mm,left:30mm,right:30mm))
  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(x=>x.name)}
  let abstract-title=meta.title + (if g("subtitle")==""{""}else{"——"+g("subtitle")})
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let root(x)=x.func()==heading and x.at("depth",default:1)==1
  let new()=pagebreak(weak:true)
  let cen(c,n:16pt,f:zh-sans,w:"regular")=align(center,{
    set par(first-line-indent:0pt,spacing:4pt,leading:4pt,justify:false)
    text(c,font:f,size:n,weight:w)
  })
  show: oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let leaf(c)=page(..sheet,header:none,footer:none,numbering:none,c)
  if not blind and g("cover_pdf")!=""{oni-embed-pdf-pages(g("cover_pdf"),pages:(1,))}
  else{leaf({
    set par(first-line-indent:0pt,spacing:7pt,leading:7pt,justify:false)
    v(24mm);cen([南京邮电大学],n:36pt,w:"bold");v(9pt);cen([毕 业 设 计（论 文）],n:36pt,w:"bold")
    v(10mm)
    let val(c)=block(stroke:(bottom:.45pt),width:100%,inset:(bottom:2pt),cen(c,n:15pt,f:face))
    let personal(k)=if blind{""}else{g(k)}
    let fields=(
      ([题　　目],abstract-title),([专　　业],g("major")),([学生姓名],names.join("、")),
      ([班级学号],(personal("student_class")+" "+personal("student_id"))),
      ([指导老师],personal("advisor")),([指导单位],personal("college")))
    align(center,grid(columns:(28mm,1fr),row-gutter:12pt,
      ..fields.map(((k,x))=>(text(k,font:zh-kai,size:16pt),val(x))).flatten()))
    v(45mm);cen([日期： #personal("begin_date") 至 #personal("end_date")],n:16pt,f:zh-kai)
  })}
  if not blind{
    if g("statement_pdf")!=""{oni-embed-pdf-pages(g("statement_pdf"),pages:(1,))}
    else{leaf({
      v(18mm);cen([毕业设计（论文）原创性声明]);v(32pt)
      set par(leading:15pt,spacing:15pt)
      [本人郑重声明：所提交的毕业设计（论文），是本人在导师指导下，独立进行研究工作所取得的成果。除文中已注明引用的内容外，本毕业设计（论文）不包含任何其他个人或集体已经发表或撰写过的作品成果。对本研究做出过重要贡献的个人和集体，均已在文中以明确方式标明并表示了谢意。]
      v(30mm);align(right,[论文作者签名：　　　　　　　 \ 日期：#g("signature_date")　　　　　　　　　　 ])
    })}
  }
  let header=cen([南京邮电大学#g("year")届本科生毕业设计（论文）],n:10.5pt,f:face)
  let folio=context cen([– #counter(page).display("1") –],n:9pt,f:face)
  let explicit(t,c,listed:true)={new();heading(t,numbering:none,outlined:listed);c}
  let decor(c,top:24pt,bot:18pt,margin:0pt)=block(sticky:true,above:top,below:bot,inset:(left:margin),c)
  let chapter-label(..ns)={
    let p=ns.pos()
    if p.len()==1{[第#numbering("一",p.first())章]}else{numbering("1.1",..p)}
  }
  let original-heading(x,body)={
    let fields=x.fields()
    let tag=fields.remove("label",default:none)
    let old-body=fields.remove("body")
    fields.insert("numbering",none)
    let hd=heading(..fields,body)
    if tag!=none{[#hd#tag]}else{hd}
  }

  set heading(numbering:chapter-label)
  show heading:it=>{
    let l=it.level
    let spaced=if l==1 and it.numbering!=none{[#context counter(heading).display(it.numbering)　#it.body]}else{it}
    set text(font:zh-sans,weight:"regular",size:if l==1 and it.numbering==none{16pt}else{(15pt,14pt,14pt).at(l - 1,default:12pt)})
    set par(first-line-indent:0pt,spacing:4pt,leading:4pt,justify:false)
    align(if l==1 and it.body!=[参考文献]{center}else{left},decor(spaced,top:if l>=3{12pt}else{24pt},
      bot:if l==1{18pt}else{6pt},margin:if l>=3{24pt}else{0pt}))
  }
  let kw(tag,x,sep)=if x.len()>0{
    v(20pt)
    block({set par(first-line-indent:0pt);strong([#tag#x.join(sep)])})
  }
  set page(..sheet,header:none,footer:none,numbering:none)
  if "abstract" in slots{
    cen([摘　要]);v(6mm);slots.abstract;kw([关键词：],meta.keywords_list,"；")
  }
  if "abstract-en" in slots{
    new()
    cen([ABSTRACT],f:latin-serif,w:"bold");v(6mm);slots.at("abstract-en");kw([Key words: ],meta.keywords_en_list,"; ")
  }
  let body=nodes(slots.body)
  if body.any(root) or "introduction" in slots or "conclusion" in slots or slots.at("appendix",default:[])!=[]{
    show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
      #text(it.body(),size:12pt)
      #h(.3em)#box(width:1fr,it.fill)#h(.3em)#context counter(page).at(it.element.location()).first()
    ]))
    explicit([目　录],outline(title:none,depth:3,indent:1em),listed:false)
  }
  set page(..sheet,header:header,footer:folio,header-ascent:5mm,footer-descent:2.5mm,numbering:none)
  counter(page).update(1);counter(heading).update(0)
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):f=>{show figure.caption:set block(above:6pt,below:12pt);f}
  show figure.where(kind:table):f=>{show figure.caption:set block(above:6pt,below:6pt);f}
  show figure.where(kind:table):f=>{
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let n=it.columns.len()
        let repeat=table.cell(colspan:n,inset:0pt,context if here().page()>f.location().page(){
          cen([表 #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))],n:10.5pt,f:face);v(5pt)
        })
        table(columns:it.columns,align:it.align,table.header(repeat,table.hline(stroke:1.5pt),..h.children,
          table.hline(stroke:.75pt)),..it.children.slice(1),table.hline(stroke:1.5pt))
      }else{it}
    }
    f
  }
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:4pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(supplement:[式],numbering:k=>[（#k）],number-align:right)
  set footnote(numbering:"1")
  show footnote.entry:set text(font:face,size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:true)
  let reset()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  if "introduction" in slots{let intro-content=slots.introduction
    let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let intro-titled=intro-nodes.any(c=>c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1)))
    if intro-titled{new();for item in intro-nodes{
        if item.func()==heading and item.depth==1{{set heading(numbering:none);item}}else{item}
      }}else{explicit([引　言],intro-content)}}
  let ch=0
  for x in body{
    if root(x){new();reset();ch+=1;x}
    else{
      set figure(numbering:k=>numbering("1.1",calc.max(1,ch),k))
      set math.equation(numbering:k=>[（#calc.max(1,ch)-#k）]);x
    }
  }
  if "conclusion" in slots{explicit([结束语],slots.conclusion)}
  if not blind and "acknowledgements" in slots{explicit([致　谢],slots.acknowledgements)}
  let bib(c)=render-bib(c,size:10.5pt,leading:5.5pt,entry-spacing:5.5pt)
  if slots.bibliography!=none and slots.bibliography!=[]{explicit([参考文献],bib(slots.bibliography))}
  if "appendix" in slots{
    let xs=nodes(slots.appendix)
    let a=0
    let first=xs.position(root)
    if first==none{explicit([附录A],[]);reset();a=1}
    else if first>0{let intro=xs.slice(0,first);let anchor=if intro.len()>0 and repr(intro.last().func())=="context"{(intro.pop(),)}else{()};xs=anchor+(xs.at(first),)+intro+xs.slice(first + 1)}
    for c in xs{
      if root(c){
        a+=1;reset();new();original-heading(c,[附录#numbering("A",a)　#c.body])
      }else{
        let l=numbering("A",calc.max(1,a))
        set figure(numbering:k=>[#l#k])
        set math.equation(numbering:k=>[(#l#[-]#k)]);c
      }
    }
  }
  if "appendix-references" in slots{explicit([附录参考文献],slots.at("appendix-references"))}
}
