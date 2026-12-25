#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default

#let oni-template(meta:(:),slots:(:))={
  // Preserve the manuscript's original semantic heading label when replacing its printed title.
  let tagged-h(old, hd) = {
    let tag = if old == none { none } else { old.at("label", default: none) }
    if tag == none { hd } else { [#hd#tag] }
  }

  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let blind=meta.is_blind
  let private(k)=if blind{""}else{g(k)}
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let frame=(paper:"a4",margin:(left:30mm,right:25mm,top:30mm,bottom:25mm),numbering:none)
  let cover-frame=(paper:"a4",margin:(left:30mm,right:25mm,top:25mm,bottom:25mm),numbering:none)
  let degree=g("degree",d:"academic")
  let pro=degree=="professional"
  let cover-title=if degree=="doctoral"{[博士学位论文]}else if pro{[硕士专业学位论文]}else{[硕士学术学位论文]}
  let new()=pagebreak(weak:true)
  let centered(x,s:16pt,w:"bold",family:zh-sans,a:0pt,b:0pt)=block(width:100%,above:a,below:b,sticky:true,align(center,{
    set par(justify:false,first-line-indent:0pt,leading:4pt,spacing:4pt)
    text(font:family,size:s,weight:w,x)
  }))
  let folio(l)=counter(page).at(l).first()
  let main(l)=query(<zuel-econ-main>).any(x=>x.location().page()<=l.page())
  let pg(l)=numbering(if main(l){"1"}else{"I"},folio(l))
  let nums(..a)={
    let d=a.pos();let i=d.last()
    if d.len()==1{[第#numbering("一",i)章]}
    else if d.len()<=3{numbering("1.1",..d)}
    else if d.len()==4{[（#numbering("一",i)）]}
    else{[（#i）]}
  }
  let prefix(hd)=if hd.numbering==none{[]}else{
    let n=numbering(hd.numbering,..counter(heading).at(hd.location()))
    if hd.level>=4{n}else{[#n#h(2em)]}
  }
  let current(l)=query(heading.where(level:1)).filter(h=>h.location().page()<=l.page()).at(-1,default:none)
  let head(l)={
    let h=current(l)
    let a=query(if main(l){<zuel-econ-main>}else{<zuel-econ-front>}).at(0,default:none)
    let odd=if a==none{true}else{calc.odd(l.page()-a.location().page()+1)}
    let t=if odd{meta.title}else if h==none{[] }
      else{[#prefix(h)#h.body]}
    centered(t,s:9pt,w:"regular",family:zh-serif)
  }
  let leaf(x)=page(..cover-frame,header:none,footer:none,x)
  set document(title:meta.title,author:names)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:2em,all:true),leading:9pt,spacing:9pt)
  if g("spine",d:false) and not blind{
    leaf({
      set text(font:zh-kai,size:15pt)
      let vertical(x)=stack(dir:ttb,spacing:0pt,..x.clusters().map(c=>text(c)))
      align(center,vertical(meta.title));v(1fr);align(center,vertical("中南财经政法大学"))
    })
    return
  }
  leaf({
    set par(justify:false,first-line-indent:0pt,leading:5pt,spacing:5pt)
    let tag(k,v)=text(size:14pt)[#k　#box(width:24mm,stroke:(bottom:.5pt),[#v])]
    grid(columns:(1.45fr,1fr),row-gutter:10pt,tag([分类号],g("clc")),tag([密级],private("confidentiality")),
      tag([U D C],g("udc")),tag([编号],private("file_number")))
    v(20mm)
    if not blind {align(center,image("zuel-wordmark.png",width:137mm,alt:"中南财经政法大学"))}
    centered(cover-title,s:22pt,family:zh-serif,w:"regular",a:8pt)
    v(25mm);centered(meta.title,s:26pt,family:zh-kai,w:"regular")
    v(1fr)
    let fields=(
      ([研究生姓名],names.join("、")),
      (if pro{[校内导师姓名、职称]}else{[指导教师姓名、职称]},private("supervisor")),
      ..(if pro{(([校外导师姓名],private("external_supervisor")),)}else{()}),
      (if pro{[专业学位类别]}else{[学科门类]},g("discipline")),
      ([专业名称],g("major")),([所在学院],private("college")),
      ([研究方向],g("research")),([入学时间],private("admission")),
    )
    align(center,grid(columns:(51mm,80mm),align:left+horizon,row-gutter:6pt,
      ..fields.map(((k,v))=>(text(k,size:14pt),block(width:100%,stroke:(bottom:.45pt),inset:(bottom:3pt),text(size:14pt,[#v])))).flatten()))
    v(25mm);centered(if private("date")==""{[年　月　日]}else{private("date")})
  })
  page(..frame,header:none,footer:none,{
    set text(font:latin-serif,lang:"en")
    v(10mm)
    centered(g("title_en",d:meta.title),s:16pt,family:latin-serif)
    v(1fr)
    if not blind {
      centered([By],s:14pt,family:latin-serif,w:"regular",b:7pt)
      centered(g("author_en",d:names.join(", ")),s:14pt,family:latin-serif,w:"regular")
    }
    v(1fr);centered(private("date_en"),s:14pt,family:latin-serif,w:"regular");v(15mm)
  })
  if not blind and private("signed_forms")!=""{oni-embed-pdf-pages(private("signed_forms"))}
  set page(..frame,header:context head(here()),header-ascent:12mm,footer:context centered(pg(here()),s:9pt,family:latin-serif,w:"regular"),footer-descent:6mm)
  counter(page).update(1)
  [#metadata(none)<zuel-econ-front>]
  set heading(numbering:nums)
  show heading: h=>context {
    let lv=h.level
    if lv==1 {centered([#prefix(h)#h.body],a:24pt,b:18pt)}
    else {
      let sz=(15pt,14pt,12pt,12pt).at(lv - 2,default:12pt)
      block(width:100%,above:(24pt,8pt,0pt,0pt).at(lv - 2,default:0pt),below:if lv==2{6pt}else{0pt},sticky:true,{
        set par(justify:false,first-line-indent:if lv<=3{0pt}else{2em},leading:4pt,spacing:4pt)
        text(size:sz,font:if lv==3{zh-serif}else{zh-sans},weight:if lv<=3{"bold"}else{"regular"})[
          #text(font:latin-serif+zh-serif,prefix(h))#h.body]
      })
    }
  }
  let named(x,listed:true)=heading(x,numbering:none,outlined:listed)
  let keys(x,xs,del)=if xs.len()>0{
    block(above:12pt,{set par(first-line-indent:2em);[#strong(x)#xs.join(del)]})
  }
  if "abstract" in slots{
    show heading: h=>centered(h.body,s:18pt,a:24pt,b:18pt)
    named([摘要],listed:false);slots.abstract;keys([关键词：],meta.keywords_list,"；");new()
  }
  if "abstract-en" in slots{
    set text(font:latin-serif,lang:"en")
    show heading: h=>centered(h.body,s:18pt,family:latin-sans,a:24pt,b:18pt)
    named([Abstract],listed:false);slots.at("abstract-en");keys([Key Words: ],meta.keywords_en_list,"; ");new()
  }
  if "abstract" in slots or "abstract-en" in slots{
    named([目录],listed:false)
    context for h in query(heading).filter(x=>x.outlined and x.level<=3) {
      block(link(h.location(),pad(left:(h.level - 1)*2em,{
        let size=if h.level==1{14pt}else{12pt}
        set text(size:size,font:zh-serif)
        set par(first-line-indent:0pt,leading:if h.level==1{10pt}else{9pt},spacing:if h.level==1{10pt}else{9pt})
        [#prefix(h)#h.body#box(width:1fr,repeat[.])#pg(h.location())]
      })))
    }
    new()
  }
  if g("figure_list",d:false){context {
    let f=figure.where(kind:image)
    let t=figure.where(kind:table)
    if query(f).len()>0{outline(title:[图目录],target:f)}
    if query(t).len()>0{outline(title:[表目录],target:t)}
    if (query(f)+query(t)).len()>0{new()}
  }}
  if "symbols" in slots{named([符号说明]);slots.symbols;new()}
  counter(page).update(1)
  [#metadata(none)<zuel-econ-main>]
  counter(heading).update(0)
  let roots=heading.where(level:1)
  let is-root(x)=x.func()==heading and x.at("depth",default:1)==1
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let group(l)={
    let a=query(<zuel-econ-appendix>).filter(x=>x.location().page()<=l.page()).at(-1,default:none)
    if a!=none{(key:a.value,app:true)}else{
      let h=query(roots).filter(x=>x.numbering!=none and x.location().page()<=l.page()).at(-1,default:none)
      (key:if h==none{1}else{counter(heading).at(h.location()).first()},app:false)
    }
  }
  let num(sel,n)=context{
    let xs=query(sel)
    let x=xs.at(n - 1,default:none)
    if x==none{[1-#n]}else{
      let g=group(x.location())
      let i=xs.slice(0,n).filter(v=>group(v.location())==g).len()
      if g.app{[#g.key#i]}else{[#(g.key)-#i]}
    }
  }
  let fs=figure.where(kind:image)
  let ts=figure.where(kind:table)
  let es=math.equation.where(block:true)
  show figure.where(kind:image):set figure(supplement:[图],numbering:n=>num(fs,n))
  show figure.where(kind:table):set figure(supplement:[表],numbering:n=>num(ts,n))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set figure.caption(separator:[　])
  set math.equation(numbering:n=>[(#num(es,n))],number-align:end)
  show math.equation.where(block:true):set align(left)
  show math.equation.where(block:true):set block(inset:(left:2em))
  set footnote.entry(separator:line(length:38.75mm,stroke:.5pt))
  show footnote.entry:set text(size:9pt,font:zh-serif)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  if "introduction" in slots{let intro-content=slots.introduction
    let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let intro-titled=intro-nodes.any(c=>c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1)))
    if not intro-titled{heading[导论]};slots.introduction;new()}
  {show heading.where(level:1):h=>{if h.numbering!=none{new()};h};slots.body}
  if "conclusion" in slots{new();{
    let section-content = slots.conclusion
    let section-nodes = if section-content.has("children") { section-content.children } else { (section-content,) }
    let section-titled = section-nodes.any(it => it.func() == heading and (it.fields().at("level", default: auto) == 1 or (it.fields().at("level", default: auto) == auto and it.fields().at("depth", default: 1) == 1)))
    if not section-titled { heading[研究结论] }; section-content
  }}
  if "summary" in slots{new();named([全文总结与研究展望]);slots.summary}
  if slots.bibliography not in (none,[]){
    new();named([参考文献])
    let e=slots.bib_entries
    if e.len()==0 {render-bib(slots.bibliography,size:12pt,leading:9pt,entry-spacing:9pt,hanging-indent:1.5em)}
    else{
      {set par(first-line-indent:0pt,hanging-indent:1.5em,leading:9pt,spacing:9pt);slots.at("bib_manual",default:none)}
      let es=e.enumerate().map(((i,x))=>x+(label:[\[#(i+1)\]],))
      oni-bib-default(mode:"hanging",entries:es,hanging-indent:1.5em,leading:9pt,entry-spacing:9pt)
    }
  }
  if not blind and "publications" in slots{
    new();named([在读期间科研成果])
    set text(size:10.5pt);set par(leading:8pt,spacing:8pt);slots.publications
  }
  let ap(n,t,old:none)={
    new()
    let a=numbering("A",n)
    [#metadata(a)<zuel-econ-appendix>]
    tagged-h(old,named(if t==[]{[附录 #a]}else{[附录 #a　#t]}))
  }
  if "appendix" in slots{
    let xs=nodes(slots.appendix)
    let n=0
    let first=xs.position(is-root)
    if first==none{n+=1;ap(n,[])}
    else{
      let prefix=xs.slice(0,first)
      if prefix.len()>0 and repr(prefix.last().func())=="context"{prefix.pop()}
      xs=(xs.at(first),)+prefix+xs.slice(first+1)
    }
    for x in xs{if is-root(x){n+=1;ap(n,x.body,old:x)}else{x}}
  }
  if not blind and "acknowledgements" in slots{
    new();named([致谢]);set text(font:zh-fangsong);slots.acknowledgements
  }
}
