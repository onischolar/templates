#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let has(x)=x not in (none,[],[ ],"",())
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let a=if meta.is_blind{()}else{meta.authors}
  let units=a.map(x=>x.affiliation_list).flatten().dedup(key:u=>u.name)
  let authorname(x,en:true)={
    let n=if en and has(x.at("name_en",default:"")){x.name_en}else{x.name}
    let ids=x.affiliation_list.map(u=>units.position(z=>z.name==u.name)+1).dedup()
    [#n#if units.len()>1 and ids.len()>0{super(ids.map(str).join(","))}#if x.at("corresponding",default:false){super(sym.ast)}]
  }
  let affline(en:true)=units.enumerate().map(((i,u))=>{
    let n=if en and has(u.at("name_en",default:"")){u.name_en}else{u.name}
    [#if units.len()>1{super(str(i+1))}#n]
  }).join(if en{[; ]}else{[；]})
  let cor=a.filter(x=>x.at("corresponding",default:false))
  if cor.len()==0{
    let first=a.find(x=>has(x.at("email",default:"")))
    if first!=none{cor=(first,)}
  }
  let cmail=cor.map(x=>x.at("email",default:"")).filter(has)
  set document(title:meta.title,author:a.map(x=>x.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center+bottom)
  set text(font:latin-serif,size:12pt,lang:"en",hyphenate:false,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:1.5em,leading:8.7pt,spacing:6pt,justify:false)
  let row(c,size:12pt,font:latin-serif,bold:false,italic:false,above:4pt,below:4pt)=if has(c){
    block(width:100%,above:above,below:below,{
      set text(font:font,size:size,top-edge:size,bottom-edge:0pt,weight:if bold{"bold"}else{"regular"},style:if italic{"italic"}else{"normal"})
      set par(first-line-indent:0pt,leading:6pt,spacing:4pt,justify:false)
      c
    })
  }
  let title()=row(meta.title,size:16pt,bold:true,below:9pt)
  let authorfront()={
    if a.len()>0{row(a.map(x=>authorname(x)).join(", "))}
    if units.len()>0{row(affline(),size:11pt,italic:true)}
  }
  let part=g("document_part",d:"main")
  let typ=g("article_type",d:"original")
  let types=(original:[Research article],review:[Review],perspective:[Perspective],brief:[Short communication])
  let cap(k)={
    let c=k.clusters()
    if c.len()>0{upper(c.first())+c.slice(1).join("")}else{""}
  }
  let abs()={
    if has(s("abstract")){row([#strong[Abstract: ]#s("abstract")])}
    if meta.keywords_list.len()>0{row([#strong[Keywords: ]#meta.keywords_list.map(cap).join(", ")])}
  }
  let chinese-front()={
    if has(g("title_zh")){row(g("title_zh"),font:zh-strong,bold:true,size:14pt)}
    if a.len()>0{row(a.map(x=>authorname(x,en:false)).join("，"),font:zh-serif)}
    if units.len()>0{row(affline(en:false),font:zh-serif,size:11pt)}
    if has(s("abstract-zh")){row([#strong[摘要：]#s("abstract-zh")],font:zh-serif)}
    if has(g("keywords_zh")){row([#strong[关键词：]#g("keywords_zh")],font:zh-serif)}
  }
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let contact()={
    if not meta.is_blind and (has(g("funding")) or cmail.len()>0 or has(g("corresponding_phone")) or has(g("corresponding_fax"))){
      footnote(numbering:_=>[],{
        if has(g("funding")){[Funding: #g("funding")];parbreak()}
        if cmail.len()>0{[Corresponding author E-mail: #cmail.join("; ")];parbreak()}
        if has(g("corresponding_phone")){[Tel.: #g("corresponding_phone")];parbreak()}
        if has(g("corresponding_fax")){[Fax: #g("corresponding_fax")]}
      })
      counter(footnote).update(0)
    }
    if meta.is_blind and has(g("funding_blind")){row([Funding: #g("funding_blind")])}
  }
  set heading(numbering:"1.1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:2):set block(above:9pt,below:5pt,sticky:true)
  show heading.where(level:1).or(heading.where(level:2)):set par(first-line-indent:0pt,justify:false)
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)):it=>context {
    [#strong[#if it.numbering!=none{counter(heading).display(it.numbering);h(.4em)}#it.body]#h(.4em)]
  }
  set math.equation(numbering:"(1)")
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:11pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(stroke:none,align:left+horizon,inset:(x:4pt,y:3pt))
  set table(stroke:(_,y)=>if y==0{(top:.9pt,bottom:.5pt)})
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show footnote.entry:f=>context {if not query(<jcps-table-note>).any(m=>m.value.loc==f.note.location()){f}}
  let table-body(body)=context {
    let start=here()
    counter("jcps-table-note").update(0)
    {
      show footnote:f=>{
        counter("jcps-table-note").step()
        context {
          let mark=numbering("a",counter("jcps-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<jcps-table-note>]
        }
      }
      align(left,body)
    }
    context {for m in query(selector(<jcps-table-note>).after(start).before(here())){
      block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
    }}
  }
  show:oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{align(left,p.captions)}
      table-body(p.body)
      if not p.above{align(left,p.captions)}
      if p.note!=none{block(above:3pt,p.note)}
    }else{
      p.body;p.captions
      if p.note!=none{block(above:3pt,p.note)}
      p.footnotes
    }
  })
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(supplement:[Appendix],numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1{[Appendix #numbering("A",ns.first())]}else{numbering("A.1",..ns)}
    })
    let nodes=s("appendix").fields().at("children",default:(s("appendix"),))
    let cuts=range(nodes.len()).filter(i=>nodes.at(i).func()==heading and nodes.at(i).fields().at("depth",default:1)==1)
    if cuts.len()==0{heading(numbering:none)[Appendix A];counter(heading).update(1)}
    s("appendix")
  }
  let refs()=if has(s("bib_manual")) or has(s("bibliography")) or slots.bib_entries.len()>0{
    heading(numbering:none)[References]
    let tr=(:)
    for ln in g("reference_translations").split("
"){
      let kv=ln.split("=")
      if kv.len()>1 and kv.first()!=""{tr.insert(kv.first(),kv.slice(1).join("="))}
    }
    if slots.bib_entries.len()>0 and tr.len()>0{
      render-bib(slots.at("bib_manual",default:none),size:11pt,leading:5pt)
      let entries=slots.bib_entries.map(e=>{
        let v=tr.at(e.key,default:none)
        if has(v){e.insert("body",v)}
        e
      })
      render-bib(oni-bib-default(mode:"hanging",entries:entries),size:11pt,leading:5pt)
    }else{render-bib(s("bibliography"),size:11pt,leading:5pt)}
  }
  let cover()={
    row([Cover letter],size:16pt,bold:true)
    title();authorfront()
    if not meta.is_blind and has(s("cover-letter")){s("cover-letter")}
    let coi=s(if meta.is_blind{"competing-interests-blind"}else{"competing-interests"})
    if has(coi){row([#strong[Conflicts of interest: ]#coi])}
  }
  let graphic()={
    row([Graphical abstract],size:16pt,bold:true)
    title();authorfront()
    if has(s("graphical-abstract")){s("graphical-abstract")}
    if has(s("graphical-abstract-text")){row(s("graphical-abstract-text"))}
  }
  if part=="cover-letter"{cover()}
  else if part=="graphical-abstract"{graphic()}
  else{
    if has(s("body")){row(types.at(typ,default:[Research article]),size:10.5pt)}
    title();authorfront();contact();abs()
    if has(s("body")){oni-run-in-headings(s("body"),levels:(3,4,5))}
    appendix()
    if not meta.is_blind and has(s("acknowledgements")){heading(numbering:none)[Acknowledgments];s("acknowledgements")}
    refs()
    if has(g("title_zh")) or has(s("abstract-zh")) or has(g("keywords_zh")){
      v(10pt);chinese-front()
    }
    if part=="preview"{
      if has(s("graphical-abstract")) or has(s("graphical-abstract-text")){pagebreak(weak:true);graphic()}
      if (not meta.is_blind and has(s("cover-letter"))) or has(s(if meta.is_blind{"competing-interests-blind"}else{"competing-interests"})){pagebreak(weak:true);cover()}
    }
  }
}
