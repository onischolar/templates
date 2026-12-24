#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let get(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:[])
  let p(x)=x not in (none,"",[],[ ])
  let research=get("article_kind") in ("research","")
  let raw=au.map(a=>a.affiliation_list).flatten()
  let units=raw.map(u=>u.name).filter(p).dedup()
  let fmt(a)={
    let ids=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup().map(u=>str(units.position(x=>x==u)+1))
    [#a.name#if units.len()>1 and ids.len()>0{super(ids.join(","))}#if a.at("corresponding",default:false){super("*")}]
  }
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:(x:24mm,top:24mm,bottom:26mm),numbering:"1",number-align:center+bottom,footer-descent:35%)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:6pt,spacing:6pt)
  let row(c,where:left,fs:12pt,weight:"regular",font:zh-serif,below:3pt)=block(width:100%,below:below,{
    set text(font:font,size:fs,weight:weight)
    set par(first-line-indent:0pt,justify:where==left)
    align(where,c)
  })
  let field(k,v)=if p(v){row([#strong(k)#v])}
  set footnote.entry(separator:line(length:45%,stroke:.5pt),gap:3pt,clearance:12pt)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt)
  // Editorial instructions specify a detachable identifying first leaf.
  if named and (au.len()>0 or ("funding","author_bio","unit_contacts","telephone","postal_code","first_author_email","corresponding_info","patent").any(k=>p(get(k)))){
    row(meta.title,where:center,fs:18pt,font:zh-sans,below:12pt)
    if au.len()>0{row(au.map(fmt).join("，"),where:center,fs:14pt,below:9pt)}
    if units.len()>0{
      for (i,u) in units.enumerate(){row([#if units.len()>1{[#(i+1). ]}#u])}
    }
    if p(get("title_en")){row(get("title_en"),where:center,fs:14pt,font:latin-serif,below:9pt)}
    let en=au.filter(a=>p(a.at("name_en",default:none)))
    if en.len()>0{row(en.map(a=>a.name_en).join(", "),where:center,font:latin-serif)}
    for (i,u) in units.enumerate(){
      let v=raw.find(x=>x.name==u and p(x.at("name_en",default:none)))
      if v!=none{row([#if units.len()>1{[#(i+1). ]}#v.name_en],where:center,fs:11pt,font:latin-serif)}
    }
    v(8pt)
    field([邮政编码：],get("postal_code"))
    field([联系电话：],get("telephone"))
    field([电子邮箱：],get("first_author_email"))
    for a in au.filter(a=>p(a.at("email",default:none))){field([#a.name（E-mail）：],a.email)}
    field([单位联系信息：],get("unit_contacts"))
    field([基金项目：],get("funding"))
    field([专利：],get("patent"))
    field([第一作者简介：],get("author_bio"))
    field([通信作者：],get("corresponding_info"))
    if p(slot("acknowledgements")){field([致谢：],slot("acknowledgements"))}
    pagebreak()
  }
  row(meta.title,where:center,fs:18pt,font:zh-serif,below:12pt)
  if p(slot("abstract")){row([#text(font:zh-sans,weight:"bold")[【摘要】]#slot("abstract")],fs:11pt)}
  if meta.keywords_list.len()>0{row([#text(font:zh-sans,weight:"bold")[【关键词】]#meta.keywords_list.join("；")],fs:11pt,below:7pt)}
  if p(get("title_en")){row(get("title_en"),fs:12pt,font:latin-serif,weight:"bold",below:5pt)}
  {
    set text(font:latin-serif+zh-serif,lang:"en")
    if p(slot("abstract-en")){row([#strong[【Abstract】]#slot("abstract-en")],fs:11pt,font:latin-serif+zh-serif)}
    if meta.keywords_en_list.len()>0{row([#strong[【Key words】]#meta.keywords_en_list.join("; ")],fs:11pt,font:latin-serif+zh-serif,below:8pt)}
  }
  set heading(numbering:"1.1.1")
  show heading:set block(sticky:true,above:9pt,below:6pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set text(font:zh-sans,size:12pt)
  show heading.where(level:1):set heading(numbering:none)
  show heading.where(level:1):it=>block(width:100%,sticky:true,align(if research{center}else{left},it))
  show heading.where(level:2):set heading(numbering:(..n)=>str(n.pos().last())+".")
  show heading.where(level:2):set text(font:zh-serif,size:12pt)
  show heading.where(level:3):set heading(numbering:(..n)=>"("+str(n.pos().last())+")")
  show heading.where(level:3):set text(font:zh-serif,size:12pt,weight:"regular")
  show heading.where(level:4):set heading(numbering:none)
  set math.equation(numbering:"(1)",number-align:end)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,align(if c.kind==table{center}else{left},c))
  show figure.where(kind:image):f=>context{
    show grid: g=>block(breakable:false,sticky:true,g)
    let parts=f.body.fields().at("children",default:(f.body,))
    if f.caption==none or parts.len() < 2 {f}else{
      let tail=parts.slice(1).join()
      let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let eng={show block:b=>if b.body.func()!=align{[Fig. #no #b.body]};tail}
      let note={show block:b=>if b.body.func()==align{b};tail}
      block(width:100%,above:9pt,below:9pt,{
        align(center,parts.first());v(4pt);f.caption
        align(left,text(font:latin-serif,size:10.5pt,eng));note
      })
    }
  }
  show figure.where(kind:table):f=>context{
    let parts=f.body.fields().at("children",default:(f.body,))
    let t=parts.first()
    if f.caption==none or t.func()!=table{f}else{
      let tail=parts.slice(1).join()
      let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let eng={show block:b=>if b.body.func()!=align{[Table #no #b.body]};tail}
      let note={show block:b=>if b.body.func()==align{b};tail}
      block(width:100%,sticky:true,above:8pt,below:5pt,{f.caption;align(center,text(font:latin-serif,size:10.5pt,eng))})
      t;note;v(8pt)
    }
  }
  set table(stroke:none,align:left+top,inset:(x:3pt,y:2.5pt))
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show table:t=>{
    let h=t.children.at(0,default:none)
    if h!=none and h.func()==table.header and not t.children.any(x=>x.func()==table.hline){
      table(columns:t.columns,align:t.align,table.header(table.hline(stroke:.8pt),..h.children,table.hline(stroke:.5pt)),..t.children.slice(1),table.hline(stroke:.8pt))
    }else{t}
  }
  slot("body")
  if p(slot("appendix")){heading(numbering:none)[附录];slot("appendix")}
  if p(slots.bibliography) or slots.bib_entries.len()>0{
    block(sticky:true,above:9pt,below:6pt,text(font:zh-sans,weight:"bold")[参考文献：])
    render-bib(slots.bibliography,size:10.5pt,leading:4.5pt,entry-spacing:4.5pt,hanging-indent:2em)
  }
}
