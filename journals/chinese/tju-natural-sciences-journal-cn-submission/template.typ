#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  // Notes in the front matter remain readable without relying on page-bottom
  // placement inside a floating full-width block.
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
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let serif=(..latin-serif,..zh-serif)
  let sans=(..latin-serif,..zh-sans)
  let g(k)=meta.at(k,default:"")
  let has(k)=k in slots
  let split(s)=s.split(regex("\s*[；;]\s*")).filter(v=>v!="")
  let affmap=meta.at("affiliations",default:()).map(a=>if repr(a).starts-with("\""){a}else{a.name})
  let units-of(s)={
    if s==""{()}
    else if s in affmap{(s,)}
    else{
      let lead=affmap.sorted(key:x=>0-x.len()).find(x=>s.starts-with(x+", "))
      if lead==none{split(s)}else{(lead,)+units-of(s.slice(lead.len()+2))}
    }
  }
  let units=authors.map(a=>a.at("affiliation_list",default:()).map(u=>u.name).filter(u=>u!="").dedup()).flatten().dedup()
  let fallback-units=authors.map(a=>a.at("affiliation_list",default:()).map(x=>x.at("name_en",default:"")).filter(x=>x!="")).flatten().dedup()
  let english-unit(u)=authors.map(a=>{
    let i=a.at("affiliation_list",default:()).map(u=>u.name).filter(u=>u!="").dedup().position(v=>v==u)
    if i==none{""}else{a.at("affiliation_list",default:()).find(x=>x.name==u).at("name_en",default:"")}
  }).find(x=>x!="")
  let frame(c,s:10.5pt,lang:"zh",face:serif)=block(breakable:true,{
    set text(font:face,size:s,lang:lang,top-edge:s,bottom-edge:0pt)
    let gap=calc.max(3pt,15.6pt-s)
    set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:true)
    c
  })
  let group(en:false)={
    let key=if en{"name_en"}else{"name"}
    let listed=if en and units.len()==0{fallback-units}else{units}
    let enabled=authors.filter(a=>a.at(key,default:"")!="")
    if enabled.len()>0{
      align(center,frame(enabled.map(a=>{
        let connected=if en and units.len()==0{a.at("affiliation_list",default:()).map(x=>x.at("name_en",default:"")).filter(x=>x!="")}else{a.at("affiliation_list",default:()).map(u=>u.name).filter(u=>u!="").dedup()}
        let marks=connected.dedup().map(u=>str(listed.position(v=>v==u)+1)).join(",")
        [#a.at(key)#if listed.len()>1 and marks!=""{super(marks)}]
      }).join(if en{", "}else{"，"}),s:if en{10.5pt}else{12pt},lang:if en{"en"}else{"zh"},face:if en{latin-serif}else{zh-fangsong}))
      for (i,u) in listed.enumerate(){
        let line=if en and units.len()>0{english-unit(u)}else{u}
        if line!=none and line!=""{
          align(center,frame([#if listed.len()>1{[#(i+1). ]}#line],s:9pt,lang:if en{"en"}else{"zh"}))
        }
      }
    }
  }
  let s(k)=slots.at(k,default:[])
  let note=true in (has("funding"),has("funding-en"),has("author-bios"),g("author_note")!="",g("corresponding_note")!="",g("received")!="",g("revised")!="")
  let firstnotes=if not blind and note {
    set text(font:serif,size:8pt,top-edge:8pt,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
    line(length:35mm,stroke:.4pt)
    if g("received")!="" or g("revised")!=""{
      [#if g("received")!=""{[收稿日期：#g("received")]}#if g("received")!="" and g("revised")!=""{[；]}#if g("revised")!=""{[修回日期：#g("revised")]}];parbreak()
    }
    if g("author_note")!="" {[作者简介：#g("author_note")];parbreak()}
    if g("corresponding_note")!="" {[通信作者：#g("corresponding_note")];parbreak()}
    if has("author-bios"){s("author-bios");parbreak()}
    if has("funding"){[基金项目：#s("funding")];parbreak()}
    if has("funding-en"){s("funding-en")}
  }
  let journal=[天津大学学报（自然科学与工程技术版）]
  let running()=context{
    let p=counter(page).get().first()
    set text(font:serif,size:8.5pt,top-edge:8.5pt,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
    let folio=[·#(p)·]
    let title=if g("short_title")==""{meta.title}else{g("short_title")}
    let who=if authors.len()==0{[]}else{[#authors.first().name#if authors.len()>1{[等]}：]}
    if p==1{
      grid(columns:(auto,1fr,auto),column-gutter:6pt,
        g("issue"),align(center,[#journal#linebreak()#text(font:latin-serif)[Journal of Tianjin University (Science and Technology)]]),g("issue_month"))
    }else if calc.even(p){
      grid(columns:(auto,1fr,auto),column-gutter:6pt,folio,align(center,journal),g("issue"))
    }else{
      grid(columns:(auto,1fr,auto),column-gutter:6pt,g("issue_month"),align(center,[#who#title]),folio)
    }
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(left:49.6pt,right:48.2pt,y:72pt),columns:2,numbering:none,header:running(),header-ascent:40%)
  set columns(gutter:21.25pt)
  set text(font:serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:21pt,all:true),leading:5.1pt,spacing:5.1pt,justify:true)
  let heads(..nums)={
    let n=nums.pos()
    if n.first()==0 and n.len()<=2{""}else{n.map(str).join(".")}
  }
  let plaintext(c)={
    if c.has("text"){c.text}
    else if c.has("children"){c.children.map(plaintext).join("")}
    else if c.has("body"){plaintext(c.body)}
    else{""}
  }
  set heading(numbering:heads)
  show heading:it=>context{
    let n=counter(heading).at(it.location())
    let intro=it.numbering!=none and it.level==1 and n.first()==1 and plaintext(it.body) in ("引言","前言","绪论","Introduction")
    let label=if it.numbering!=none and not intro{numbering(it.numbering,..n)}else{""}
    if intro{counter(heading).update(0)}
    let fs=if it.level==1{12pt}else{10.5pt}
    let gap=if it.level==1{8pt}else{5.1pt}
    set par(first-line-indent:0pt,leading:5.1pt,spacing:5.1pt)
    block(sticky:true,above:gap,below:4pt,text(font:if it.level<=2{sans}else{zh-kai},size:fs,top-edge:fs,weight:if it.level<=2{"bold"}else{"regular"},[
      #if label!=""{[#label#h(.72em)]}#it.body
    ]))
  }
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set text(size:7.5pt)
  show figure.where(kind:table):set table(stroke:none,align:center+horizon,inset:(x:2pt,y:2.5pt))
  set figure.caption(separator:h(.6em))
  show figure.caption:set text(font:serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.caption.where(position:top):set text(font:sans,weight:"bold")
  show figure.where(kind:image):f=>{
    show figure.caption.where(position:bottom):c=>{
      show block.where(above:.35em):t=>if t.body.func()==align{t}else{
        context align(center,text(font:latin-serif,size:9pt)[Fig.#if c.numbering!=none{c.counter.display(c.numbering)} #t.body]);parbreak()
      }
      c
    }
    f
  }
  show figure.where(kind:table):f=>{
    let parts=if f.body.func()==[].func(){f.body.children}else{()}
    let bilingual=f.caption!=none and parts.len()==2 and parts.first().func()==table
    show block.where(above:.35em):it=>if not bilingual or it.body.func()==align{it}
    show table:t=>{
      let row=t.children.at(0,default:none)
      if row!=none and row.func()==table.header and not t.children.any(c=>c.func()==table.hline){
        let trans=if bilingual{
          table.cell(colspan:row.children.len(),inset:0pt,context if here().page()==f.location().page(){
            show block.where(above:.35em):it=>if it.body.func()!=align{
              context align(center,text(font:latin-serif,size:9pt,weight:"bold")[Tab.#f.caption.counter.display(f.caption.numbering) #it.body])
            }
            parts.last()
          })
        }else{table.cell(colspan:row.children.len(),inset:0pt,[])}
        table(columns:t.columns,table.header(trans,table.hline(stroke:.75pt),..row.children,table.hline(stroke:.5pt)),..t.children.slice(1),table.hline(stroke:.75pt))
      }else{t}
    }
    f
  }
  show regex("[!-~]{43,}"):it=>it.text.clusters().chunks(9).map(x=>x.join("")).join(sym.zws)
  let front()={
    align(center,frame(text(font:sans,weight:"bold",meta.title),s:18pt,lang:"zh"))
    v(7pt);group()
    v(9pt)
    if has("abstract"){frame([#text(font:sans,weight:"bold")[摘要：]#s("abstract")],s:9pt,face:zh-kai)}
    if meta.keywords_list.len()>0{frame([#text(font:sans,weight:"bold")[关键词：]#meta.keywords_list.join("；")],s:9pt,face:zh-kai)}
    let indexes=(("clc","中图分类号"),("doc_code","文献标志码"),("article_no","文章编号")).filter(x=>g(x.first())!="")
    if indexes.len()>0{frame(indexes.map(x=>[#strong(x.last()+ "：")#g(x.first())]).join(h(1.2em)),s:9pt)}
    if g("title_en")!="" or has("abstract-en"){
      v(12pt)
      if g("title_en")!=""{align(center,frame(g("title_en"),s:14pt,lang:"en"))}
      group(en:true)
      v(8pt)
      if has("abstract-en"){frame([#strong[Abstract: ]#s("abstract-en")],s:10pt,lang:"en")}
      if meta.keywords_en_list.len()>0{frame([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],s:10pt,lang:"en")}
    }
  }
  context if measure(front(),width:210mm-49.6pt-48.2pt).height < 440pt{
    place(top,scope:"parent",float:true,clearance:10pt,block(width:100%,front()))
  }else{
    set page(columns:1)
    front()
  }
  if not blind and note {place(bottom,scope:"parent",float:true,clearance:7pt,block(width:100%,firstnotes))}
  slots.body
  if not blind and has("acknowledgements"){heading([致谢],numbering:none);s("acknowledgements")}
  if s("bibliography") not in (none,[]){heading([参考文献],numbering:none);render-bib(s("bibliography"),size:9pt,leading:4pt,entry-spacing:4pt)}
  if has("appendix"){{
      let ap-content=s("appendix")
      let ap-items=ap-content.fields().at("children",default:(ap-content,))
      let ap-has-title=ap-items.any(x=>x.func()==heading and x.depth==1)
      counter(heading).update(0)
      let ap-heading(..ns)={
        let nums=ns.pos()
        if nums.len()==1 {[附录 #numbering("A",nums.first())]}
        else {numbering("A.1",..nums)}
      }
      set heading(numbering:ap-heading,supplement:[附录])
      let render-appendix(run,index)={
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        let ap-number(n)=numbering("A1",index,n)
        show figure.where(kind:image):set figure(numbering:ap-number)
        show figure.where(kind:table):set figure(numbering:ap-number)
        set math.equation(numbering:n=>[(#ap-number(n))])
        run.join()
      }
      if not ap-has-title {
        heading(numbering:none)[附录 A]
        counter(heading).update(1)
        render-appendix(ap-items,1)
      }else{
        let ap-run=()
        let ap-index=1
        let ap-started=false
        for it in ap-items {
          if it.func()==heading and it.depth==1 {
            if ap-started {
              render-appendix(ap-run,ap-index)
              ap-run=()
              ap-index+=1
            }
            ap-started=true
          }
          ap-run.push(it)
        }
        render-appendix(ap-run,ap-index)
      }
    }}
}
