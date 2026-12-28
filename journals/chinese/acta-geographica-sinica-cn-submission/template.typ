#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let blind=meta.is_blind
  let people=if blind{()}else{meta.authors}
  let s(k)=slots.at(k,default:[])
  let m(k)=meta.at(k,default:"")
  let song=latin-serif+zh-serif
  let hei=zh-strong
  let fang=zh-fangsong
  set document(title:meta.title,author:people.map(a=>a.name),keywords:meta.keywords_list)
  let published=not blind and m("editor_layout")==true
  let header=context if published{
    let p=here().page()
    let who=people.at(0,default:(:)).at("name",default:"")
    let v=m("volume");let issue=m("issue")
    let vol=if v!=""{[第#v 卷]}else{[]}
    let no=if issue!=""{[第#issue 期]}else{[]}
    set text(font:song,size:8pt)
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
    let origin=meta.at("first_page",default:0)
    let folio=if origin>0{str(origin + p - 1)}else{[]}
    if p==1{
      grid(columns:(1fr,2fr,1fr),align:(left,center,right),
        [#vol #no#if m("date_zh")!=""{linebreak();m("date_zh")}],
        [地 理 学 报#linebreak()#text(font:latin-serif)[ACTA GEOGRAPHICA SINICA]],
        [#if v!=""{[Vol.#v]}#if issue!=""{[, No.#issue]}#if m("date_en")!=""{linebreak();m("date_en")}])
    }else if calc.even(p){
      grid(columns:(1fr,2fr,1fr),align:(left,center,right),folio,[地 理 学 报],vol)
    }else{
      grid(columns:(1fr,4fr,1fr),align:(left,center,right),no,
        [#if who!=""{[#who#if people.len()>1{[ 等]}：]}#if m("running_title")!=""{m("running_title")}else{meta.title}],folio)
    }
    line(length:100%,stroke:.4pt)
  }
  set page(width:521.65pt,height:736.8pt,margin:(x:56.7pt,top:56.7pt,bottom:34pt),header:header,header-ascent:4pt,footer:none,numbering:none)
  set text(font:song,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  set par(leading:5.1pt,spacing:5.1pt,first-line-indent:(amount:21pt,all:true),justify:true)
  let units(a,key)=a.at("affiliation_list",default:()).filter(u=>u.at("name",default:"")!="").map(u=>if key=="affiliation_en" and u.at("name_en",default:"")!=""{u.name_en}else{u.name})
  let all=people.map(a=>units(a,"affiliation")).flatten().dedup()
  let corr=people.find(a=>a.at("corresponding",default:false)==true)
  let centerline(c,font:song,size:10.5pt,leading:3pt,weight:"regular")=block(width:100%,{
    set par(leading:leading,spacing:leading,first-line-indent:0pt,justify:false)
    align(center,text(c,font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt))
  })
  let author-lines(english:false)={
    let key=if english{"name_en"}else{"name"}
    let valid=people.filter(a=>a.at(key,default:"")!="")
    if valid.len()>0{
      centerline(valid.map(a=>{
        let nums=units(a,"affiliation").dedup().map(u=>all.position(x=>x==u)).filter(i=>i!=none).map(i=>str(i+1))
        [#a.at(key)#if nums.len()>0{super([#nums.join(",")])}]
      }).join(if english{", "}else{"，"}),font:if english{latin-serif}else{fang},size:if english{10.5pt}else{14pt},weight:"regular")
      let rows=all.enumerate().map(((i,u))=>{
        let translated=people.map(a=>{
          let j=units(a,"affiliation").position(x=>x==u)
          if j==none{""}else{units(a,"affiliation_en").at(j,default:"")}
        }).find(x=>x!="")
        let value=if english{translated}else{u}
        if value not in (none,""){[#(i+1). #value]}
      }).filter(x=>x!=none)
      if rows.len()>0{v(3pt);centerline([(#rows.join(if english{[;#linebreak()]}else{"；"}))],font:if english{latin-serif}else{song},size:if english{7.5pt}else{9pt},leading:3pt)}
    }
  }
  let item(lead,c,english:false)=if c not in (none,"",[]){
    block(width:100%,above:3pt,below:0pt,{
      let size=if english{10.5pt}else{9pt}
      set text(font:if english{latin-serif}else{song},size:size,top-edge:size)
      set par(first-line-indent:0pt,leading:10pt,spacing:10pt)
      [#text(font:if english{latin-serif}else{hei},size:if english{10pt}else{9pt},weight:"bold",lead)#c]
    })
  }
  let notes=if blind{()}else{
    let a=people.at(0,default:(:))
    let bio=if s("author-bio")!=[]{s("author-bio")}else if a.at("biography",default:"")!="" or a.at("email",default:"")!=""{
      [#a.at("name",default:"") #a.at("biography",default:"")#if a.at("email",default:"")!=""{[　E-mail: #link("mailto:"+a.email)]}]
    }else{[]}
    (
      if published and (m("received")!="" or m("revised")!=""){[#if m("received")!=""{[收稿日期：#m("received")　]}#if m("revised")!=""{[修订日期：#m("revised")]}]},
      if s("funding")!=[]{[基金项目：#s("funding")#if s("funding-en")!=[]{[ \[Foundation: #s("funding-en")\]]}]},
      if bio!=[]{[作者简介：#bio]},
      if s("corresponding-bio")!=[]{[通讯作者：#s("corresponding-bio")]},
    ).filter(x=>x!=none)
  }
  if notes.len()>0{
    place(bottom,float:true,clearance:6pt,block(width:100%,{
      set text(size:7.5pt,top-edge:7.5pt)
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
      notes.join(parbreak())
    }))
  }
  pad(x:31.5pt,{
    centerline(meta.title,font:hei,size:18pt,leading:5pt)
    if m("subtitle")!=""{v(4pt);centerline(m("subtitle"),font:hei,size:16pt,leading:4pt)}
    if people.len()>0{v(6pt);author-lines()}
    if s("abstract")!=[]{v(15.6pt);item([摘要：],s("abstract"))}
    if meta.keywords_list.len()>0{item([关键词：],meta.keywords_list.join("；"))}
    if published and m("doi")!=""{item([DOI: ],m("doi"))}
  })
  v(8pt)
  set heading(numbering:(..x)=>{
    let nums=x.pos()
    if nums.len()==4{numbering("(1)",nums.last())}else{numbering("1.1",..nums)}
  })
  show heading:set par(first-line-indent:0pt,leading:5.1pt,spacing:5.1pt)
  show heading:set block(sticky:true,above:4.68pt,below:4.68pt)
  show heading.where(level:1):set block(above:23.4pt,below:15.6pt)
  show heading.where(level:2):set block(above:6.24pt,below:6.24pt)
  show heading.where(level:4):set block(inset:(left:21pt))
  show heading.where(level:1):set text(font:song,size:14pt,top-edge:14pt,weight:"regular")
  show heading.where(level:2):set text(font:hei,size:10pt,top-edge:10pt,weight:"bold")
  show heading.where(level:3):set text(font:hei,size:10.5pt,weight:"regular")
  show raw.where(block:true):oni-raw-block
  show link:l=>{show regex("\\S{37,}"):x=>x.text.clusters().chunks(10).map(v=>v.join()).join(sym.zws);l}
  set math.equation(numbering:"(1)",number-align:end,supplement:[式])
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:song,size:9pt,top-edge:9pt)
  show figure.caption.where(position:top):set text(font:hei,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
  show figure.caption:set align(center)
  show figure.caption.where(position:top):c=>block(sticky:true,c)
  show figure.where(kind:image):f=>{
    show figure.caption.where(position:bottom):c=>{
      show block.where(above:.35em):x=>if x.body.func()==align{x}else{
        context centerline([Fig. #if c.numbering!=none{c.counter.display(c.numbering)} #x.body],font:latin-serif,size:8pt)
      }
      c
    }
    f
  }
  set table(stroke:none,align:center+horizon,inset:(x:3pt,y:3pt))
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:3.6pt,spacing:3.6pt,justify:false)
  show figure.where(kind:table):f=>{
    let parts=f.body.at("children",default:())
    let bilingual=f.caption!=none and parts.len()==2 and parts.first().func()==table
    show block.where(above:.35em):it=>if not bilingual or it.body.func()==align{it}
    show table:t=>{
      let hdr=t.children.at(0,default:none)
      if hdr!=none and hdr.func()==table.header and not t.children.any(x=>x.func()==table.hline){
        let cap=if bilingual{table.cell(colspan:hdr.children.len(),inset:0pt,context if here().page()==f.location().page(){
          show block.where(above:.35em):it=>if it.body.func()!=align{
            context centerline([Tab. #f.caption.counter.display(f.caption.numbering) #it.body],font:latin-serif,size:8pt)
          }
          parts.last()
        })}else{table.cell(colspan:hdr.children.len(),inset:0pt,[])}
        table(columns:t.columns,table.header(cap,table.hline(stroke:.6pt),..hdr.children,table.hline(stroke:.35pt)),..t.children.slice(1),table.hline(stroke:.6pt))
      }else{t}
    }
    f
  }
  slots.body
  let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附录 " + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:[节])
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none)[附录]}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }
  if s("appendix")not in (none,[],[ ]){render-appendix(s("appendix"))}
  if not blind and s("acknowledgements")!=[]{
    block(above:5pt,{
      set par(first-line-indent:0pt,leading:10pt,spacing:10pt)
      [#text(font:hei,weight:"bold")[致谢　]#text(font:song,s("acknowledgements"))]
    })
  }
  if slots.bib_entries.len()>0 or slots.at("bibliography",default:none) not in (none,[]){
    block(sticky:true,above:3pt,below:3pt,text(font:hei,weight:"bold",size:10.5pt)[参考文献 (References)])
    { set text(size:7.5pt,top-edge:7.5pt); set par(first-line-indent:0pt,leading:8pt,spacing:8pt,justify:false);slots.at("bib_manual", default: none) }
    for e in slots.bib_entries{
      block(width:100%,breakable:true,below:4pt,{
        set text(size:7.5pt,top-edge:7.5pt)
        set par(first-line-indent:0pt,leading:8pt,spacing:8pt,justify:false)
        if e.target!=none{[#metadata(none)#label(e.target)]}
        if e.label==none{e.body}else{grid(columns:(auto,1fr),column-gutter:.5em,e.label,e.body)}
      })
    }
  }
  if m("title_en")!="" or s("abstract-en")!=[] or meta.keywords_en_list.len()>0{
    pad(x:31.5pt,block(above:12pt,{
      if m("title_en")!=""{centerline(m("title_en"),font:latin-serif,size:14pt,leading:4pt)}
      if people.any(a=>a.at("name_en",default:"")!=""){v(5pt);author-lines(english:true)}
      if s("abstract-en")!=[]{item([Abstract: ],s("abstract-en"),english:true)}
      if meta.keywords_en_list.len()>0{item([Key words: ],meta.keywords_en_list.join("; "),english:true)}
    }))
  }
}
