#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let render-appendix(doc) = {
    if doc in (none, [], [ ]) { return }
    counter(heading).update(0)
    set heading(numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    }, supplement: [附录])
    let part(run) = if run.len() > 0 { context {
      let letter = numbering("A", calc.max(1, counter(heading).get().first()))
      let num(n) = letter + str(n)
      show figure.where(kind: image): set figure(numbering: num)
      show figure.where(kind: table): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      run.join()
    }}
    let items = if doc.func() == [].func() { doc.children } else { (doc,) }
    let run = ()
    if not items.any(it => it.func() == heading and it.depth == 1) {
      heading[ ]
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items {
      if it.func() == heading and it.depth == 1 {
        part(run)
        run = ()
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        it
      } else { run.push(it) }
    }
    part(run)
  }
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
    [#n#if ids.len()>0 or a.at("corresponding",default:false){super([#if ids.len()>0{ids.join(",")}#if a.at("corresponding",default:false){text("*")}])}]
  }).join(if english{[, ]}else{[，]})
  let addr(english:false)=units.enumerate().filter(((i,u))=>not english or en-unit(u.name)!=none).map(((i,u))=>[
    #[#(i+1) ]
    #if english{en-unit(u.name).name_en}else{u.name}
  ]).join(if english{[; ]}else{[；]})
  let face=(..zh-serif,..latin-serif).dedup()
  let sans=(..zh-sans,..latin-sans).dedup()
  let title-row(content,size:10.5pt,font:face,strong:false,aligning:center,above:3.2pt,below:3.2pt)=block(width:100%,above:above,below:below,{
    set par(first-line-indent:0pt,justify:aligning==left,leading:5.5pt,spacing:5.5pt)
    align(aligning,text(font:font,size:size,weight:if strong{"bold"}else{"regular"},top-edge:size,bottom-edge:0pt,content))
  })
  set document(title:meta.title,author:aa.map(a=>a.name))
  let frame=(paper:"a4",margin:(x:20mm,top:25mm,bottom:16mm),footer:none,
    header:context{
      let pg=counter(page).get().first()
      set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
      set text(font:face,size:9pt,top-edge:9pt,bottom-edge:0pt)
      if pg==1{
        align(center,[岩　土　力　学]);linebreak();align(center,text(font:latin-serif)[Rock and Soil Mechanics])
      }else{
        grid(columns:(1fr,auto,1fr),
          align(left,if calc.rem(pg,2)==0{str(pg)}else{[]}),
          [岩　土　力　学],
          align(right,if calc.rem(pg,2)==1{str(pg)}else{[]}))
      }
      v(3pt);line(length:100%,stroke:.75pt)
    },header-ascent:8pt)
  set page(..frame,columns:2)
  set columns(gutter:21pt)
  set text(font:face,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.5pt,spacing:5.5pt,justify:true)
  set footnote.entry(separator:line(length:40mm,stroke:.5pt),clearance:8pt,gap:4pt,indent:0pt)
  show footnote.entry:set text(size:7.5pt,font:face,top-edge:7.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2.5pt,spacing:2.5pt,justify:false)
  let notes=if named{
    let corr-details=g("corresponding_details")
    let corr-auto=aa.filter(a=>a.at("corresponding",default:false) and has(a.at("email",default:"")) and (not has(corr-details) or not str(corr-details).contains(a.email))).map(a=>[#a.name，E-mail: #a.email])
    let corr=(if has(corr-details){(corr-details,)}else{()})+corr-auto
    let rows=(
      if has(g("received_date")) or has(g("accepted_date")){[#if has(g("received_date")){[收稿日期：#g("received_date")]}#if has(g("accepted_date")){[　　录用日期：#g("accepted_date")]}]}else{none},
      if has(g("funding")){[基金项目：#g("funding")]}else{none},
      if has(g("funding_en")){[This work was supported by #g("funding_en")]}else{none},
      if has(g("author_bio")){[第一作者简介：#g("author_bio")]}else{none},
      if corr.len()>0{[通信作者：#corr.join([；])]}else{none}
    ).filter(has)
    if rows.len()>0{block(width:100%,breakable:true,{
      set text(font:face,size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:2.5pt,spacing:2.5pt,justify:false)
      line(length:40mm,stroke:.5pt);v(3pt)
      rows.join(linebreak())
    })}
  }
  let front=block(width:100%,{
    if has(g("doi")) or has(g("cstr")){grid(columns:(1fr,1fr),align(left,if has(g("doi")){[DOI：#g("doi")]}else{[]}),align(right,if has(g("cstr")){[CSTR: #g("cstr")]}else{[]}))}
    v(12pt)
  title-row(meta.title,size:22pt,font:sans,strong:true,above:12pt,below:12pt)
  if aa.len()>0{title-row(names(),size:14pt,font:zh-kai+latin-serif,strong:true)}
  if units.len()>0{title-row([（#addr()）],size:7.5pt)}
  if has(s("abstract")){title-row([#text(font:sans,weight:"bold")[摘　要：]#s("abstract")],size:9pt,aligning:left)}
  if meta.keywords_list.len()>0{title-row([#text(font:sans,weight:"bold")[关　键　词：]#meta.keywords_list.join("；")],size:9pt,aligning:left)}
  if has(g("classification")) or has(g("document_code")) or has(g("article_number")){
    title-row([#if has(g("classification")){[中图分类号：#g("classification")]}#if has(g("document_code")){[　　文献标识码：#g("document_code")]}#if has(g("article_number")){[　　文章编号：#g("article_number")]}],size:9pt,aligning:left)
  }
  if has(g("title_en")){title-row(g("title_en"),size:14pt,font:latin-serif,strong:true,above:14pt,below:8pt)}
  if aa.any(a=>has(a.at("name_en",default:""))){title-row(names(english:true),font:latin-serif)}
  if units.any(u=>en-unit(u.name)!=none){title-row([(#addr(english:true))],font:latin-serif,size:7.5pt)}
  if has(s("abstract-en")){title-row([#text(font:latin-serif,weight:"bold")[Abstract: ]#s("abstract-en")],size:9pt,aligning:left)}
  if meta.keywords_en_list.len()>0{title-row([#text(font:latin-serif,weight:"bold")[Key words: ]#meta.keywords_en_list.join("; ")],size:9pt,aligning:left)}
  })
  context{
    let note-h=if has(notes){measure(notes,width:170mm).height}else{0pt}
    let front-h=measure(front,width:170mm).height
    if front-h + note-h > 580pt{
      set page(..frame,columns:1)
      if has(notes) and note-h < 200pt{place(bottom,scope:"parent",float:true,clearance:8pt,notes)}
      front
      if has(notes) and note-h >= 200pt{notes}
    }else{
      if has(notes) and note-h < 200pt{place(bottom,scope:"parent",float:true,clearance:8pt,notes)}
      place(top,scope:"parent",float:true,clearance:8pt,front)
      if has(notes) and note-h >= 200pt{notes}
    }
  }
  let body=s("body")
  set heading(numbering:(..n)=>if n.pos().len()<=3{numbering("1.1",..n.pos())}else{numbering("（1）",n.pos().last())})
  show heading:h=>block(width:100%,sticky:true,above:if h.level==1{13.5pt}else{5.5pt},below:if h.level==1{13.5pt}else{5.5pt},{
    set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt)
    text(h,size:if h.level==1{14pt}else{10.5pt},font:face,weight:if h.level==2{"bold"}else{"regular"})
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
      let translation={show block:x=>if x.body.func()!=align{[Fig.#no #x.body]};tail}
      let note={show block:x=>if x.body.func()==align{align(left,text(size:9pt,[注：#x.body.body]))};tail}
      let carry=block(width:100%,above:10pt,below:10pt,breakable:block.breakable,align(center,{
        bits.first();v(5pt);f.caption;text(size:9pt,weight:"bold",translation);note
      }))
      if f.scope=="parent" and f.placement!=none{place(top,scope:"parent",float:true,clearance:5pt,carry)}else{carry}
    }
  }
  set table(stroke:(_,y)=>(top:if y==0{1pt},bottom:if y==0{.5pt}),align:left+top,inset:(x:3pt,y:2.5pt))
  show table:set text(size:7.5pt)
  show table:set par(first-line-indent:0pt,justify:false,leading:2.8pt,spacing:2.8pt)
  show table:t=>align(center,block(breakable:true,stroke:(bottom:1pt),t))
  show figure.where(kind:table):f=>context{
    let bits=f.body.fields().at("children",default:(f.body,))
    let t=bits.first()
    if f.caption==none or t.func()!=table{f}
    else{
      let tail=bits.slice(1).join()
      let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let translation={show block:x=>if x.body.func()!=align{[Table #no #x.body]};tail}
      let note={show block:x=>if x.body.func()==align{align(left,text(size:9pt,[注：#x.body.body]))};tail}
      let carry=block(width:100%,above:10pt,below:10pt,breakable:true,{
        block(width:100%,sticky:true,above:0pt,below:5pt,{f.caption;align(center,text(font:face,size:9pt,weight:"bold",translation))})
        {show block:set block(breakable:true);t}
        note
      })
      if f.scope=="parent" and f.placement!=none{place(top,scope:"parent",float:true,clearance:5pt,carry);place.flush()}else{carry}
    }
  }
  set math.equation(numbering:"(1)",supplement:[式])
  if has(s("body")){s("body")}
  if has(s("appendix")){render-appendix(s("appendix"))}
  if named and has(s("acknowledgements")){title-row([致谢：#s("acknowledgements")],aligning:left)}
  if has(s("bibliography")){
    block(width:100%,sticky:true,above:8pt,below:8pt,align(center,text(font:face,size:10.5pt,weight:"bold")[参 考 文 献]))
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
      set text(size:9pt)
      render-bib(slots.at("bib_manual", default: none),size:9pt,leading:6.55pt,entry-spacing:6.55pt)
      oni-bib-default(entries:items,leading:6.55pt,entry-spacing:6.55pt)
    }else{render-bib(s("bibliography"),size:9pt,leading:6.55pt,entry-spacing:6.55pt)}
  }
  if has(g("innovation")){title-row([创新点：#g("innovation")],aligning:left)}
}
