#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k,d:"")=meta.at(k,default:d)
  let blind=meta.is_blind
  let personal(k)=if blind{""}else{g(k)}
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let phd=g("doctor",d:false)
  let degree=if phd{"博士"}else{"硕士"}
  let print=g("print_duplex",d:false) and not blind
  let spec=(paper:"a4",margin:(x:31.8mm,y:25.4mm))
  let face=latin-serif+zh-serif
  let sans=latin-serif.slice(0,-2)+zh-sans
  let kai=zh-kai
  let cen(c,n:12pt,f:face,w:"regular")=align(center,{
    set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:0pt)
    text([#c],font:f,size:n,weight:w,top-edge:1em,bottom-edge:0pt)
  })
  let view(c)=page(..spec,header:none,footer:none,numbering:none,{set par(spacing:0pt);c})
  let blank()=if print{view([])}
  let new()=pagebreak(weak:true)
  let before-cut=[#metadata(none)<xzu-before-cut>]
  let after-cut=[#metadata(none)<xzu-after-cut>]
  let chapter-cut()=if print{before-cut;pagebreak(to:"odd",weak:true);after-cut}else{new()}
  let nodes(x)=if x.func()==[].func(){x.children}else{(x,)}
  let chapter(x)=x.func()==heading and x.depth==1
  let body=nodes(slots.body)
  let front="abstract" in slots or "abstract-en" in slots or body.any(chapter) or "symbols" in slots
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(font:face,size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),spacing:10pt,justify:true,leading:10pt)
  view({
    set par(first-line-indent:0pt,leading:4pt,justify:false)
    align(right,block(width:47mm,stroke:(left:.5pt,right:.5pt,top:.5pt,bottom:.5pt),inset:(x:3pt,y:3pt),
      grid(columns:(20mm,1fr),row-gutter:3pt,align:top,
        [学校代码：],[10694],[学　　号：],personal("student_id"),[密　　级：],personal("confidentiality"))))
    v(2mm);align(center,image("school.png",height:46mm));v(9mm)
    cen(if phd{[博　士　学　位　论　文]}else{[硕　士　学　位　论　文]},n:20pt,w:"bold")
    if not phd{v(2mm);cen(if g("professional",d:false){[（专业学位）]}else{[（学术学位）]},n:14pt,w:"bold")}
    v(if phd{14mm}else{6mm});cen(meta.title,n:26pt,f:kai)
    if g("title_en")!=""{v(3mm);cen(g("title_en"),n:20pt,f:latin-serif)}
    v(10mm)
    if not blind{
      let items=(
        ([姓　　名：],names.join("、")),([指导教师：],g("advisor")),([],g("coadvisor")),([],g("third_advisor")),
        ([学　　院：],g("college")),([专　　业：],g("major")),([研究方向：],g("research")),([完成日期：],g("completed")),
      )
      let usable=items.filter(((k,x))=>k!=[] or x!="")
      block(inset:(x:20mm),grid(columns:(34mm,1fr),row-gutter:3pt,align:top,
        ..usable.map(((k,x))=>(text(k,size:14pt),block(width:100%,stroke:(bottom:.4pt),inset:(bottom:1pt),text(x,size:14pt)))).flatten()))
    }else{
      block(inset:(x:28mm),grid(columns:(32mm,1fr),row-gutter:6pt,align:top,
        ..([姓　　名：],[指导教师：],[学　　院：],[专　　业：],[研究方向：],[完成日期：]).map(k=>(k,block(width:100%,stroke:(bottom:.4pt),height:12pt))).flatten()))
    }
  });blank()
  if not blind{
    if g("signed_pdf")!=""{oni-embed-pdf-pages(g("signed_pdf"),pages:(1,))}
    else{view({
      cen([西藏大学研究生学位论文作者声明],n:18pt,f:sans,w:"bold");v(18pt)
      set text(size:14pt,top-edge:1em);set par(leading:11pt)
      [本人声明：本人呈交的学位论文是本人在导师指导下取得的研究成果。对前人及其他人员对本文的启发和贡献已在论文中做出了明确的声明，并表示了谢意。论文中除了特别加以标注和致谢的地方外，不包含其他人和其它机构已经发表或者撰写过的研究成果。]
      parbreak()
      [本人同意学校根据《中华人民共和国学位条例暂行实施办法》等有关规定保留本人学位论文并向国家有关部门或资料库送交论文或者电子版，允许论文被查阅和借阅；本人授权西藏大学可以将本人学位论文的全部或者部分内容编入有关数据库进行检索，可以采用影印、缩印或者其它复制手段和汇编学位论文（保密论文在解密后应遵守此规定）。]
      v(32pt)
      grid(columns:(1fr,1fr),column-gutter:8mm,row-gutter:15pt,
        [学位论文作者签名：],[指导教师签名：],[签字日期：　年　月　日],[签字日期：　年　月　日])
    })};blank()
  }
  let section(t,c,cut:true)={if cut{chapter-cut()};heading(t,numbering:none);c}
  set heading(numbering:(..q)=>if q.pos().len()==1{[第#q.pos().first()章]}else{numbering("1.1",..q.pos())})
  show heading:it=>{
    let l=it.level
    let n=if it.body in ([摘　要],[ABSTRACT]){18pt}else if l==1{16pt}else if l==2{14pt}else{12pt}
    set text(font:if it.body==[ABSTRACT]{latin-serif}else{sans},size:n,weight:"bold")
    set par(first-line-indent:0pt,justify:false,leading:5pt)
    align(if l==1{center}else{left},block(above:if l < 4{6pt}else{3pt},below:(24pt,12pt,6pt,3pt).at(l - 1,default:3pt),sticky:true,it))
  }
  let logical(loc,key)={
    let first=query(key).at(0,default:none)
    loc.page() - (if first==none{loc.page()}else{first.location().page()}) + 1
  }
  let folio(loc)={
    let start=query(<xzu-body>).at(0,default:none)
    let rom=start==none or loc.page() < start.location().page()
    let n=logical(loc,if rom{<xzu-pre>}else{<xzu-body>})
    numbering(if rom{"I"}else{"1"},n)
  }
  let empty(loc)=print and query(<xzu-before-cut>).zip(query(<xzu-after-cut>)).any(((a,b))=>
    a.location().page() < loc.page() and loc.page() < b.location().page())
  let head(pre)=context if not empty(here()){
    let n=logical(here(),if pre{<xzu-pre>}else{<xzu-body>})
    let title=if calc.odd(n){meta.title}else{[西藏大学#(degree)学位论文]}
    if pre{[#metadata(none)<xzu-pre>]}else{[#metadata(none)<xzu-body>]}
    cen(title,n:10pt);v(2pt);line(length:100%,stroke:.4pt)
  }
  let foot=context if not empty(here()){cen([– #folio(here()) –],n:8pt,f:latin-serif)}
  let words(label,values,en:false)=if values.len()>0{
    v(12pt);block({
      set par(first-line-indent:0pt)
      [#text(label,font:if en{latin-serif}else{sans},weight:"bold")#values.join(if en{", "}else{"，"})]
    })
  }
  if front{
    set page(..spec,header:head(true),header-ascent:6mm,footer:foot,footer-descent:7mm,numbering:none)
    if "abstract" in slots{
      section([摘　要],{slots.abstract;words([关键词：],meta.keywords_list)},cut:false)
    }
    if "abstract-en" in slots{
      section([ABSTRACT],{
        set text(font:latin-serif,lang:"en")
        slots.at("abstract-en");words([KEY WORDS: ],meta.keywords_en_list,en:true)
      },cut:"abstract" in slots)
    }
    if body.any(chapter){
      show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
        #text(it.body(),font:if it.level==1{sans}else{face},size:12pt)
        #h(.25em)#box(width:1fr,repeat([· ]))#h(.25em)#context folio(it.element.location())
      ]))
      section([目　录],outline(title:none,depth:3,indent:l=>(0em,1.8em,3.2em).at(l,default:3.2em)),cut:"abstract" in slots or "abstract-en" in slots)
    }
    if "symbols" in slots{section([中英术语表],columns(2,slots.symbols))}
  }
  if print and front{before-cut;pagebreak(to:"odd",weak:true)}
  set page(..spec,header:head(false),header-ascent:6mm,footer:foot,footer-descent:7mm,numbering:none)
  if print and front{after-cut}
  set figure.caption(separator:h(1em))
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:0pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):f=>{
    show table:t=>{
      let h=t.children.at(0,default:none)
      if h!=none and h.func()==table.header and f.numbering!=none and not t.children.any(x=>x.func()==table.hline){
        let n=h.children.len()
        let more=context if here().page()>f.location().page(){block(above:0pt,below:0pt,inset:(bottom:6pt),align(right,[续表 #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))]))}
        table(columns:t.columns,table.header(table.cell(colspan:n,inset:0pt,more),table.hline(stroke:1.5pt),
          ..h.children,table.hline(stroke:1pt)),..t.children.slice(1),table.hline(stroke:1.5pt))
      }else{t}
    }
    f
  }
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:3pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:5.5pt,spacing:0pt)
  set math.equation(supplement:[式],number-align:right)
  show math.equation:set par(leading:0pt)
  let circ(n)=if n>0 and n < 21{str.from-unicode(0x245f+n)}else{str(n)}
  set footnote(numbering:circ)
  set footnote.entry(indent:0pt)
  show footnote.entry:it=>block(breakable:false,context [
    #link(it.note.location(),circ(counter(footnote).at(it.note.location()).first()))#h(.5em)#it.note.body
  ])
  show footnote.entry:set text(font:face,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt)
  let reset()={
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
  }
  let parts(xs,app:false)={
    let j=0
    if app and not xs.any(chapter){chapter-cut();j=1;heading([附录 A],numbering:none)}
    let first=if app{xs.position(chapter)}else{none}
    for (idx,x) in xs.enumerate(){
      if first!=none and idx < first{continue}
      if chapter(x){
        if app or j>0{chapter-cut()}
        j+=1;reset()
        if app{
          let prefix=if idx==first{xs.slice(0,idx)}else{()}
          if prefix.len()>0 and repr(prefix.last().func())=="context"{prefix.pop()}
          let tag=x.at("label",default:none)
          let h=heading([附录 #numbering("A",j)　#x.body],numbering:none)
          if tag==none{h}else{[#h#tag]}
          {let label(n)=[#numbering("A",j)–#n];set figure(numbering:label);set math.equation(numbering:n=>[(#label(n))]);prefix.join()}
        }else{x}
      }else{
        let c=calc.max(1,j)
        let label(n)=[#numbering(if app{"A"}else{"1"},c)–#n]
        set figure(numbering:label)
        set math.equation(numbering:n=>[(#label(n))])
        x
      }
    }
  }
  parts(body)
  if slots.bibliography!=none and slots.bibliography!=[]{section([参考文献],render-bib(slots.bibliography,size:10.5pt,leading:5pt,entry-spacing:0pt))}
  if "appendix" in slots{parts(nodes(slots.appendix),app:true)}
  if blind and "highlights" in slots{section([攻读学位期间科研成果],slots.highlights)}
  if not blind and "publications" in slots{section([攻读学位期间科研成果],slots.publications)}
  if not blind and "acknowledgements" in slots{section([致谢],slots.acknowledgements)}
}
