#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let records=meta.at("affiliations",default:())
  let units-of(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(u=>u!="").dedup()
  let units=authors.map(units-of).flatten().dedup()
  let cn=latin-serif+zh-serif
  let sans=zh-sans
  let kai=zh-kai
  let paper=(paper:"a4",margin:30mm,header:none,footer:none)
  let p(x,n:10.5pt,f:cn,w:"regular",a:left,l:3pt,keep:false)=block(width:100%,sticky:keep,{
    set text(font:f,size:n,weight:w,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:l,spacing:l,justify:a==left)
    align(a,x)
  })
  let mid(x,n:10.5pt,f:cn,w:"regular")=p(x,n:n,f:f,w:w,a:center)
  let b(x)=text(font:sans,weight:"bold",x)
  let references(entries,gap)={
    set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:false)
    for e in entries{
      block(width:100%,breakable:true,below:gap,{
        if e.target!=none{[#metadata(none)#label(e.target)]}
        if e.label==none{e.body}else{grid(columns:(auto,1fr),column-gutter:.5em,e.label,e.body)}
      })
    }
  }
  let cn-name(n)={let match=n.match(regex("^\\p{Han}{2}$"));if match==none{n}else{n.clusters().join("　　")}}
  let en-unit(u)={
    let reg=records.find(x=>not repr(x).starts-with("\"") and x.name==u and x.at("name_en",default:"")!="")
    let au=authors.map(a=>a.at("affiliation_list",default:()).filter(x=>x.name==u).map(x=>x.at("name_en",default:"")).find(x=>x!="")).find(x=>x not in (none,""))
    if reg!=none{reg.name_en}else if au!=none{au}else{""}
  }
  let person-data(en:false)={
    let names=authors.map(a=>{
      let n=if en{a.at("name_en",default:"")}else{cn-name(a.name)}
      let i=if units.len()>1{units-of(a).map(u=>str(units.position(x=>x==u)+1)).join(",")}else{""}
      if n==""{[]}else{[#n#if i!=""{super(i)}]}
    }).filter(x=>x!=[])
    if names.len()>0{mid(names.join(if en{[, ]}else{[，]}),n:12pt,f:if en{latin-serif}else{kai});v(4pt)}
    let work=units.enumerate().map(((i,u))=>{
      let x=if en{en-unit(u)}else{u}
      if x==""{[]}else{[#if units.len()>1{[#(i+1). ]}#x]}
    }).filter(x=>x!=[])
    if work.len()>0{mid([（#work.join(if en{[; ]}else{[；]})）],f:if en{latin-serif}else{cn})}
  }
  let people=authors.filter(a=>a.at("corresponding",default:false))
  let contact(en:false)={
    let valid=people.map(a=>{
    let n=if en{a.at("name_en",default:"")}else{cn-name(a.name)}
    let extra=if en{""}else{g("contact_credentials")}
    if n==""{[]}else{[#n#if extra!=""{[，#extra]}#if g("contact_phone")!=""{if en{[; Tel: #g("contact_phone")]}else{[；电话：#g("contact_phone")]}}#if a.at("email",default:"")!=""{[#if en{[; E-mail: ]}else{[；E-mail：]}#link("mailto:"+a.email,a.email)]}]}
    }).filter(x=>x!=[])
    if valid.len()==0{[]}else{valid.join(if en{[; ]}else{[；]})}
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(..paper)
  set text(font:cn,size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:21pt,all:true),justify:true,leading:2pt,spacing:2pt)
  show regex("[!-~]{65,}"):x=>x.text.clusters().chunks(15).map(z=>z.join("")).join(sym.zws)
  mid(meta.title,n:18pt,f:sans,w:"bold")
  if authors.len()>0{v(8pt);person-data()}
  if s("abstract")!=[]{v(7pt);p([#b[摘　　要：]#s("abstract")])}
  if meta.keywords_list.len()>0{p([#b[关键词：]#meta.keywords_list.join("；")])}
  let tags=(("clc","中图分类号："),("doc_code","文献标志码："),("article_number","文章编号：")).filter(x=>g(x.first())!="")
  if tags.len()>0{p(tags.map(x=>[#b(x.last())#g(x.first())]).join([　　]))}
  if not blind and (g("funding")!="" or contact()!=[]){
    place(bottom,float:true,clearance:9pt,block(width:100%,{
      line(length:40mm,stroke:.5pt);v(3pt)
      if g("funding")!=""{p([基金项目：#g("funding")])}
      if contact()!=[]{p([通信作者：#contact()])}
    }))
  }
  set heading(numbering:"1.1")
  show heading:hd=>context{
    let i=hd.level
    let n=if i==1{14pt}else{10.5pt}
    let number=if hd.numbering==none{[]}else{numbering(hd.numbering,..counter(heading).at(hd.location()))}
    let label=[#if number!=[]{[#number　　]}#hd.body]
    let g=if i==1{12.5pt}else{2pt}
    block(width:100%,sticky:true,above:g,below:g,p(label,n:n,f:if i < 3{sans}else{cn},w:if i < 3{"bold"}else{"regular"}))
  }
  set enum(numbering:(..ns)=>{
    let q=ns.pos()
    let n=q.last()
    if q.len()==1{numbering("（1）",n)}else if q.len()==2{numbering("1)",n)}else{numbering("①",n)}
  })
  set math.equation(supplement:[式],numbering:"(1)",number-align:right)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set align(center)
  show figure.caption:set text(size:9pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
  show figure.where(kind:image):f=>{
    show block.where(above:.35em):z=>{
      let lead=z.body.at("children",default:(z.body,)).first().at("text",default:"")
      if f.caption==none or z.body.func()==align or lead.starts-with("("){z}else{context mid([Fig. #f.caption.counter.display(f.numbering)#h(.6em)#z.body],n:9pt,f:latin-serif);parbreak()}
    }
    f
  }
  let table-styling(t,head,english:[],is-english:false)=table(columns:t.columns,
    table.header(..(if is-english{(table.cell(colspan:head.children.len(),inset:0pt,english),)}else{()}),
      table.hline(stroke:.8pt),..head.children,table.hline(stroke:.5pt)),
    ..t.children.slice(1),table.hline(stroke:.8pt))
  set table(stroke:none,align:center+horizon,inset:(x:2.5pt,y:3pt))
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show figure.where(kind:table):f=>{
    let ch=f.body.at("children",default:())
    let bil=f.caption!=none and ch.len()==2 and ch.first().func()==table
    show block.where(above:.35em):z=>if not bil or z.body.func()==align{z}
    show table:t=>{
      let hd=t.children.at(0,default:none)
      if hd==none or hd.func()!=table.header or t.children.any(x=>x.func()==table.hline){t}else{
        let en=if not bil{[]}else{context if here().page()==f.location().page(){
          show block.where(above:.35em):z=>if z.body.func()!=align{context mid([Table #f.caption.counter.display(f.numbering)#h(.5em)#z.body],n:9pt,f:latin-serif)}
          ch.last()
        }}
        table-styling(t,hd,english:en,is-english:bil)
      }
    }
    f
  }
  show raw.where(block:true):oni-raw-block
  slots.body
  if not blind and s("acknowledgements")!=[]{v(12.5pt);p([致谢],f:kai,keep:true);{set text(font:kai);s("acknowledgements")}}
  if slots.bibliography not in (none,[],[ ]){
    v(10pt);p([参考文献],f:sans,w:"bold",keep:true)
    let data=g("reference_translation").split("\n").map(x=>x.split("｜")).filter(x=>x.len()==2)
    {slots.at("bib_manual",default:none);if slots.bib_entries.len()>0{references(slots.bib_entries.map(e=>{
      let q=data.find(x=>x.first()==e.key)
      if e.lang!="en" and q!=none and q.last()!=""{e.insert("body",[#e.body#linebreak()#text(font:latin-serif,q.last())])}
      e
    }),2pt)}}
  }
  if s("appendix")!=[]{
    v(10pt)
    let app-label = [附录]
    let app = s("appendix")
    let app-number(..args) = {
      let ns = args.pos()
      if ns.len() == 1 { [#app-label #numbering("A", ns.first())] } else { numbering("A.1", ..ns) }
    }
    let app-item-number(n) = [#numbering("A", calc.max(1, counter(heading).get().at(0, default: 1)))#n]
    set heading(numbering: app-number, supplement: app-label)
    counter(heading).update(0)
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(math.equation).update(0)
    show heading.where(level: 1): h => {
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
      h
    }
    show figure.where(kind: image): set figure(numbering: app-item-number)
    show figure.where(kind: table): set figure(numbering: app-item-number)
    show math.equation.where(block: true): set math.equation(numbering: n => [(#app-item-number(n))])
    let children = app.at("children", default: (app,))
    if not children.any(h => h.func() == heading and h.depth == 1) {
      heading(numbering: none, [#app-label A])
      counter(heading).update(1)
    }
    app
  }
  let en=g("title_en")
  if en!="" or s("abstract-en")!=[] or meta.keywords_en_list.len()>0{
    v(15pt)
    if en!=""{mid(en,n:16pt,f:latin-serif,w:"bold")}
    if authors.len()>0{v(6pt);person-data(en:true)}
    if s("abstract-en")!=[]{v(6pt);p([#strong[Abstract:] #s("abstract-en")],f:latin-serif)}
    if meta.keywords_en_list.len()>0{p([#strong[Key words:] #meta.keywords_en_list.join("; ")],f:latin-serif)}
    if not blind{
      if g("funding_en")!=""{p([#strong[Foundation item:] #g("funding_en")],f:latin-serif)}
      if contact(en:true)!=[]{p([#strong[Corresponding author:] #contact(en:true)],f:latin-serif)}
    }
  }
}
