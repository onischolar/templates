#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  // Preserve any note supplied in the abstract as a parenthetical note;
  // the spanning abstract cannot retain a page-bottom footnote.
  let abstract-note(c, en:false) = {
    show footnote: note => if en {[(#note.body)]} else {[（#note.body）]}
    c
  }
  let contains-note(c) = if c in (none,[],[ ],"") {false}
    else if c.func() == footnote {true}
    else if c.has("children") {c.children.any(contains-note)}
    else if c.has("body") {contains-note(c.body)}
    else {false}
  let slots = slots
  for k in ("abstract","abstract-en") {
    let c = slots.at(k,default:none)
    if contains-note(c){slots.insert(k,abstract-note(c,en:k=="abstract-en"))}
  }

  show:oni-academic-defaults
  show: oni-caption-en-above
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let ok(x)=x not in (none,[],[ ],"",())
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let all-units=authors.map(a=>a.affiliation_list).flatten()
  let units=all-units.map(u=>u.name).filter(ok).dedup()
  let translated(u)=all-units.find(x=>x.name==u and ok(x.at("name_en",default:none)))
  let no(u)=str(units.position(x=>x==u)+1)
  let names(en:false)=authors.map(a=>{
    let name=a.at(if en{"name_en"}else{"name"},default:"")
    let ids=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not en or translated(u)!=none)).dedup().map(no)
    if ok(name){[#name#if units.len()>1 and ids.len()>0{super(ids.join(","))}]}
  }).filter(ok).join(if en{", "}else{"，"})
  let addresses(en:false)={
    let list=units.filter(u=>not en or translated(u)!=none).map(u=>[
      #if units.len()>1{[#no(u). ]}#if en{translated(u).name_en}else{u}
    ])
    if list.len()>0{[(#list.join(if en{[；]}else{[；]}))]}
  }
  let ink=black
  let row(c,size:9pt,font:zh-serif,weight:"regular",pos:left,above:0pt,below:0pt,sticky:false)=if ok(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:if size>14pt{7pt}else{13.5pt-size},spacing:5pt,justify:pos==left)
      align(pos,c)
    })
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:20mm,top:33mm,bottom:20mm),columns:2,
    header:context {
      set text(font:zh-serif,size:8.5pt)
      if counter(page).get().first()==1{
        align(center,text(font:zh-strong,size:12pt)[草地学报])
        align(center,text(font:latin-serif,size:8pt)[ACTA AGRESTIA SINICA])
      }else{
        align(center,[草地学报])
      }
      line(length:100%,stroke:.5pt)
    },
    numbering:"1",number-align:center)
  set columns(gutter:27pt)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.5pt,spacing:5.5pt,justify:true)
  let front={
    row(meta.title,size:19.5pt,font:zh-strong,pos:center,above:10pt,below:12pt,sticky:true)
    row(names(),size:11pt,font:zh-kai,pos:center,below:5pt,sticky:true)
    row(addresses(),size:9pt,pos:center,below:10pt)
    if ok(s("abstract")){row([#text(font:zh-strong)[摘 要：]#s("abstract")],size:10.5pt)}
    if meta.keywords_list.len()>0{
      row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],size:10.5pt,above:5pt)
    }
    if ok(g("clc")){row([#text(font:zh-strong)[中图分类号：]#g("clc")],size:10.5pt)}
    row(g("title_en"),size:14pt,font:latin-serif,weight:"bold",pos:center,above:12pt,below:8pt,sticky:true)
    row(names(en:true),size:11pt,font:latin-serif,pos:center,sticky:true)
    row(addresses(en:true),font:latin-serif,pos:center,below:10pt)
    if ok(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],size:10.5pt,font:latin-serif)}
    if meta.keywords_en_list.len()>0{
      row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],size:10.5pt,font:latin-serif,above:5pt)
    }
  }
  let notes={
    if not blind{
      if ok(g("funding")){row([基金项目：#g("funding")],size:8pt)}
      if ok(g("bio")){row([作者简介：#g("bio")],size:8pt)}
      let email=authors.map(a=>a.at("email",default:"")).filter(ok).dedup().join("；")
      let contact=if ok(g("corresponding")){g("corresponding")}else{email}
      if ok(contact){row([通信作者：#contact],size:8pt)}
      if ok(g("contact")){row([联系方式：#g("contact")],size:8pt)}
    }
  }
  if g("front_mode")=="separate"{
    page(columns:1,{
      front
      if ok(notes){v(12pt);line(length:38%,stroke:.5pt);notes}
    })
  }else{
    place(top,scope:"parent",float:true,clearance:12pt,block(width:100%,front))
    if ok(notes){place(bottom,scope:"parent",float:true,clearance:8pt,block(width:100%,{
      line(length:38%,stroke:.5pt);notes
    }))}
  }
  set par.line(numbering:n=>text(size:7.5pt,str(n)),number-clearance:5pt) if g("line_numbers")==true
  show raw:set par.line(numbering:none)
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,size:10.5pt,weight:"regular")
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:3):set text(font:zh-kai)
  show heading:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show heading:set block(above:8pt,below:8pt,sticky:true)
  show heading.where(level:1):it=>if it.body in ([引言],[前言],[Introduction]){counter(heading).update(0)} else{it}
  set figure(numbering:"1",gap:5pt)
  show figure:set block(above:12pt,below:12pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show figure.caption:set align(center)
  set table(align:left+top,inset:(x:3pt,y:2pt))
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  show footnote.entry:set text(size:8pt,font:zh-serif)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  if ok(s("body")){s("body")}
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
  if ok(s("appendix")){render-appendix(s("appendix"), bare:{heading(numbering:none)[附录]})}
  if not blind and ok(s("acknowledgements")){row([致谢：],font:zh-strong,sticky:true);s("acknowledgements")}
  if ok(s("bibliography")) or slots.at("bib_entries",default:()).len()>0{
    row([参考文献：],size:12pt,font:zh-strong,above:8pt,below:8pt,sticky:true)
    {
      set par.line(numbering:none)
      set par(justify:false)
      render-bib(s("bibliography"),size:9pt,leading:3pt,hanging-indent:2em)
    }
  }
}
