#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(x)=x not in (none,[],[ ],"",())
  let named=not meta.is_blind
  let aa=if named{meta.authors}else{()}
  let units=aa.map(a=>a.affiliation_list).flatten().filter(u=>has(u.name)).dedup(key:u=>u.name)
  let all-units=aa.map(a=>a.affiliation_list).flatten()
  let en-unit(n)=all-units.find(u=>u.name==n and has(u.at("name_en",default:"")))
  let names(english:false)=aa.filter(a=>not english or has(a.at("name_en",default:""))).map(a=>{
    let n=if english{a.name_en}else{a.name}
    let ids=a.affiliation_list.filter(u=>has(u.name)).map(u=>str(units.position(x=>x.name==u.name)+1)).dedup()
    [#n#if (units.len()>1 and ids.len()>0) or (not english and a.at("corresponding",default:false)){super([#if units.len()>1 and ids.len()>0{ids.join(",")}#if not english and a.at("corresponding",default:false){text("**")}])}]
  }).join(if english{[, ]}else{[，]})
  let addr(english:false)=units.enumerate().filter(((i,u))=>not english or en-unit(u.name)!=none).map(((i,u))=>[
    #if units.len()>1{[#(i+1) ]}
    #if english{en-unit(u.name).name_en}else{u.name}
  ]).join(if english{[; ]}else{[；]})
  let face=(..zh-serif,..latin-serif).dedup()
  let sans=(..zh-sans,..latin-sans).dedup()
  let title-row(content,size:10.5pt,font:face,strong:false,aligning:center,above:3.2pt,below:3.2pt)=block(width:100%,above:above,below:below,{
    set par(first-line-indent:0pt,justify:aligning==left,leading:5.5pt,spacing:5.5pt)
    align(aligning,text(font:font,size:size,weight:if strong{"bold"}else{"regular"},top-edge:size,bottom-edge:0pt,content))
  })
  set document(title:meta.title,author:aa.map(a=>a.name))
  set page(paper:"a4",margin:(x:25.4mm,top:25.4mm,bottom:25.4mm),numbering:"1",number-align:center+bottom,footer-descent:18pt)
  set text(font:face,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.25pt,spacing:5.25pt,justify:true)
  set footnote.entry(separator:line(length:40mm,stroke:.5pt),clearance:8pt,gap:4pt,indent:0pt)
  show footnote.entry:set text(size:8pt,font:face,top-edge:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2.5pt,spacing:2.5pt,justify:false)
  let notes=if named{
    let details=g("corresponding_details")
    let corr=aa.filter(a=>a.at("corresponding",default:false) and has(a.at("email",default:"")) and (not has(details) or not str(details).contains(a.email))).map(a=>[#a.name；E-mail：#a.email])
    let contact=(if has(details){(details,)}else{()})+corr
    let rows=(
      if has(g("funding")){[\* #g("funding")]}else{none},
      if has(g("author_bio")){[作者简介：#g("author_bio")]}else{none},
      if contact.len()>0{[\*\* 通信作者：#contact.join([；])]}else{none}
    ).filter(has)
    if rows.len()>0{block(width:100%,breakable:true,{
      set text(font:face,size:8pt,top-edge:8pt,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
      line(length:40mm,stroke:.5pt);v(3pt);rows.join(linebreak())
    })}
  }
  title-row([#meta.title#if named and has(g("funding")){super(text("*"))}],size:20pt,font:sans,strong:true,above:12pt,below:10pt)
  if aa.len()>0{title-row(names(),size:10.5pt,font:sans)}
  if units.len()>0{title-row([（#addr()）],size:9pt)}
  if has(s("abstract")){title-row([#text(font:sans,weight:"bold")[摘　要：]#s("abstract")],size:9pt,aligning:left)}
  if meta.keywords_list.len()>0{title-row([#text(font:sans,weight:"bold")[关键词：]#meta.keywords_list.join("；")],size:9pt,aligning:left)}
  if has(g("classification")) or has(g("document_code")) or has(g("article_number")){
    title-row([#if has(g("classification")){[中图分类号：#g("classification")]}#if has(g("document_code")){[　　文献标识码：#g("document_code")]}#if has(g("article_number")){[　　文章编号：#g("article_number")]}],size:9pt,aligning:left)
  }
  if named and has(g("doi")){title-row([doi：#g("doi")],size:9pt,aligning:left)}
  if has(g("title_en")){title-row(g("title_en"),size:12pt,font:latin-serif,strong:true,above:12pt,below:6pt)}
  if aa.any(a=>has(a.at("name_en",default:""))){title-row(names(english:true),font:latin-serif,size:9pt)}
  if units.any(u=>en-unit(u.name)!=none){title-row([(#addr(english:true))],font:latin-serif,size:9pt)}
  if has(s("abstract-en")){title-row([#text(font:latin-serif,weight:"bold")[Abstract：]#s("abstract-en")],size:9pt,aligning:left)}
  if meta.keywords_en_list.len()>0{title-row([#text(font:latin-serif,weight:"bold")[Keywords：]#meta.keywords_en_list.join("；")],size:9pt,aligning:left)}
  context if has(notes){
    let height=measure(notes,width:159.2mm).height
    if height<=130pt{place(bottom,float:true,clearance:8pt,notes)}else{notes}
  }
  let body=s("body")
  set heading(numbering:(..n)=>if n.pos().first()==0 {[]}else if n.pos().len()<=3{numbering("1.1",..n.pos())}else{numbering("(1)",n.pos().last())})
  show heading:h=>block(width:100%,sticky:true,above:if h.level==1{11pt}else{6pt},below:if h.level==1{7pt}else{5.5pt},{
    set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt)
    text(h,size:if h.level==1{12pt}else{10.5pt},font:if h.level<=2{sans}else{face},weight:if h.level<=2{"bold"}else{"regular"})
  })
  set figure(gap:5pt,placement:none)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  set figure.caption(separator:h(.55em))
  show figure.caption:c=>block(width:100%,above:0pt,below:0pt,sticky:c.kind==table,align(center,{
    set par(first-line-indent:0pt,leading:2.8pt,spacing:2.8pt)
    text(c,size:9pt,font:face,weight:"bold")
  }))
  show figure.where(kind:image):f=>context{
    let bits=f.body.fields().at("children",default:(f.body,))
    if f.caption==none {f}
    else{
      let tail=if bits.len()>1{bits.slice(1).join()}else{[]}
      let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let translation={show block:x=>if x.body.func()!=align{[Fig #no #x.body]};tail}
      let note={show block:x=>if x.body.func()==align{align(left,text(size:9pt,[注：#x.body.body]))};tail}
      block(width:100%,above:10pt,below:10pt,align(center,{
        bits.first();v(5pt);f.caption;text(size:9pt,weight:"bold",translation);note
}))
    }
  }
  set table(stroke:(_,y)=>(top:if y==0{.8pt},bottom:if y==0{.4pt}),align:left+top,inset:(x:3pt,y:2.5pt))
  show table:set text(size:8pt)
  show table:set par(first-line-indent:0pt,justify:false,leading:2.8pt,spacing:2.8pt)
  show table:t=>align(center,block(breakable:true,stroke:(bottom:.8pt),t))
  show figure.where(kind:table):f=>context{
    let bits=f.body.fields().at("children",default:(f.body,))
    let t=bits.first()
    if f.caption==none or t.func()!=table{f}
    else{
      let tail=bits.slice(1).join()
      let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let translation={show block:x=>if x.body.func()!=align{[Tab #no #x.body]};tail}
      let note={show block:x=>if x.body.func()==align{align(left,text(size:9pt,[注：#x.body.body]))};tail}
      let carry=block(width:100%,above:10pt,below:10pt,breakable:t.children.len()>9,{
        block(width:100%,sticky:true,above:0pt,below:5pt,{f.caption;align(center,text(font:face,size:9pt,weight:"bold",translation))})
        {show block:set block(breakable:true);t}
        note
      })
      carry
    }
  }
  set math.equation(numbering:"(1)",supplement:[式])
  if has(s("body")){
    show heading.where(level:1):h=>if h.body in ([引言],[前言],[Introduction]){counter(heading).update(0)}else{h}
    s("body")
  }
  if has(s("appendix")){{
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
  if named and has(s("acknowledgements")){title-row([致谢：#s("acknowledgements")],aligning:left)}
  if has(s("bibliography")){
    block(width:100%,sticky:true,above:8pt,below:8pt,align(center,text(font:sans,size:10.5pt,weight:"bold")[参 考 文 献]))
    let tr=g("reference_translation").split("\n").map(l=>l.split("｜")).filter(x=>x.len()==2 and x.last()!="")
    let overrides=g("reference_text").split("\n").map(l=>l.split("｜")).filter(x=>x.len()==2 and x.last()!="")
    if slots.at("bib_entries",default:()).len()>0 and (tr.len()>0 or overrides.len()>0) {
      let items=slots.bib_entries.map(e=>{
        let v=tr.find(x=>x.first()==e.key)
        let o=overrides.find(x=>x.first()==e.key)
        if o!=none{e.insert("body",if e.label==none{[#text("["+str(e.index)+"] ")#text(o.last())]}else{text(o.last())})}
        if e.lang=="zh" and v!=none{e.insert("body",[#e.body#linebreak()#text(v.last(),font:latin-serif)])}
        e
      })
      set text(size:8pt)
      set par(justify:false)
      render-bib(slots.at("bib_manual",default:none),size:8pt,leading:4.5pt,entry-spacing:4.5pt)
      oni-bib-default(entries:items,leading:4.5pt,entry-spacing:4.5pt)
    }else{render-bib(s("bibliography"),size:8pt,leading:4.5pt,entry-spacing:4.5pt)}
  }
  if named and has(g("received_date")){title-row([（本文于#g("received_date")收到）],size:9pt,aligning:right,above:8pt)}
}
