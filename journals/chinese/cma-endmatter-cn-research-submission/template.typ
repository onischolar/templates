#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default, render-bib
#let oni-template(meta:(:),slots:(:))={
  let oni-export-notice(en, zh, tw) = {
    let lang = meta.at("lang", default: "en-US")
    let code = meta.at("lang_code", default: "en")
    text(style:"italic",if lang in ("zh-TW","zh-HK","zh-Hant"){tw}else if code=="zh"{zh}else{en})
  }
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let cn=latin-serif+zh-serif
  let hei=zh-strong
  let plain(c,fs:10.5pt,pitch:23.4pt,font:cn,weight:"regular",style:"normal",edge:left,hang:0pt)=if c not in ([],none,""){
    block(width:100%,{
      set text(font:font,size:fs,weight:weight,style:style,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,hanging-indent:hang,leading:pitch - fs,spacing:pitch - fs,justify:edge==left)
      align(edge,c)
    })
  }
  let note(tag,k,en:false,private:false)=if m(k)!="" and (not private or not blind){
    plain([#strong(tag)#m(k)],font:if en{latin-serif}else{cn})
  }
  let units(a)=a.at("affiliation_list",default:()).filter(u=>u.at("name",default:"") not in ("",none))
  let all-units=authors.map(units).flatten()
  let us=all-units.map(u=>u.name).dedup()
  let bylines(en:false)={
    if authors.len()>0{
      let nn=if en{"name_en"}else{"name"}
      let all=authors.filter(a=>a.at(nn,default:"")!="").map(a=>{
        let ix=units(a).map(u=>str(us.position(x=>x==u.name)+1)).dedup()
        [#a.at(nn)#if us.len()>1 and ix.len()>0{super(ix.join(","))}]
      })
      if all.len()>0{plain(all.join(if en{", "}else{[　]}),font:if en{latin-serif}else{cn},style:if en{"italic"}else{"normal"})}
      for (i,u) in us.enumerate(){
        let txt=if not en{u}else{
          let provided=all-units.find(x=>x.name==u and x.at("name_en",default:"") not in ("",none))
          if provided==none{""}else{provided.name_en}
        }
        if txt not in ("",none){plain([#if us.len()>1{[#super(str(i+1)) ]}#txt],font:if en{latin-serif}else{cn},style:if en{"italic"}else{"normal"})}
      }
    }
    let ck=if en{"correspondence_en"}else{"correspondence"}
    let ct=if en{[Corresponding author: ]}else{[通信作者：]}
    if not blind{
      if m(ck)!=""{note(ct,ck,en:en,private:true)}
      else{
        let contacts=authors.filter(x=>x.at("corresponding",default:false))
        if contacts.len()==0{let fallback=authors.find(x=>x.at("email",default:"") not in (none,""));if fallback!=none{contacts=(fallback,)}}
        if contacts.len()>0{
          let rows=contacts.map(a=>{
            let name=if en and a.at("name_en",default:"")!=""{a.name_en}else{a.name}
            [#name#if a.at("email",default:"") not in ("",none){[, #a.email]}]
          })
          plain([#strong(ct)#rows.join(if en{"; "}else{"；"})],font:if en{latin-serif}else{cn})
        }
      }
    }
  }
  let abstract(en:false)={
    let en-labels=("Objective","Methods","Results","Conclusions")
    let cn-labels=("目的","方法","结果","结论")
    let name=("objective","methods","results","conclusions")
    let a=name.zip(if en{en-labels}else{cn-labels}).map(((k,label))=>{
      let c=s("abstract-"+(if en{"en"}else{"zh"})+"-"+k)
      if c!=[]{[#strong(label)#h(.55em)#c]}
    }).filter(x=>x!=none)
    let raw=s(if en{"abstract-en"}else{"abstract"})
    let data=if a.len()>0{if raw not in (none,[],[ ],""){[#raw#parbreak()#a.join([　])]}else{a.join([　])}}else{raw}
    if data!=[]{
      show figure.where(kind: image): _ => if en{[ (Figure omitted from abstract; move to the main text.) ]}else{[（摘要中的图未排入，请移至正文。）]}
      show figure.where(kind: table): _ => if en{[ (Table omitted from abstract; move to the main text.) ]}else{[（摘要中的表未排入，请移至正文。）]}
      show table: _ => if en{[ (Table omitted from abstract; move to the main text.) ]}else{[（摘要中的表未排入，请移至正文。）]}
      show image: _ => if en{[ (Image omitted from abstract; move to the main text.) ]}else{[（摘要中的图片未排入，请移至正文。）]}
      plain([#strong(if en{[【Abstract】]}else{[【摘要】]}) #data],font:if en{latin-serif+zh-serif}else{cn})
    }
  }
  show:oni-academic-defaults
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:20mm,y:20mm),header:none,footer:none)
  set text(font:cn,size:10.5pt,top-edge:1em,bottom-edge:0pt,lang:"zh")
  set par(leading:12.9pt,spacing:12.9pt,first-line-indent:(amount:21pt,all:true),justify:true)
  set footnote.entry(separator:none)
  show footnote.entry:f=>context {
    if not query(<cma-local-table-note>).any(m=>m.value.loc==f.note.location()){f}
  }
  plain(meta.title,fs:16pt,pitch:31.2pt,weight:"bold")
  bylines()
  abstract()
  if meta.keywords_list.len()>0{plain([#strong[关键词：]#meta.keywords_list.join("；")])}
  note([基金项目：],"funding",private:true)
  note([临床试验注册：],"registration",private:true)
  if m("title_en")!=""{v(8pt);plain(m("title_en"),fs:16pt,pitch:31.2pt,font:latin-serif,weight:"bold")}
  bylines(en:true)
  abstract(en:true)
  if meta.keywords_en_list.len()>0{plain([#strong[【Key words】] #meta.keywords_en_list.join("; ")],font:latin-serif+zh-serif)}
  note([Fund program: ],"funding_en",en:true,private:true)
  note([Trial registration: ],"registration_en",en:true,private:true)
  if s("abstract")!=[] or s("abstract-en")!=[]{v(10.5pt)}
  let body=slots.body
  let f=body.at("children",default:(body,)).find(x=>x.func()==heading and x.depth==1)
  let intro=f!=none and f.body in ([前言],[绪论],[引言],[Introduction])
  set heading(numbering:(..c)=>{
    let d=c.pos()
    if d.len()==1{[]}
    else if d.len()==2{numbering("1.",d.last())}
    else if d.len()==3{numbering("（1）",d.last())}
    else{numbering("①",d.last())}
  })
  show heading:t=>context{
    let num=if t.numbering==none{[]}else{numbering(t.numbering,..counter(heading).at(t.location()))}
    if not (intro and t.depth==1 and t.body==f.body){
      block(sticky:true,above:if t.depth==1{8pt}else{4.5pt},below:3pt,
        plain([#if num!=[]{[#num#h(.7em)]}#t.body],fs:if t.depth==1{12pt}else{10.5pt},
          weight:"bold",edge:if t.depth==1{center}else{left}))
    }
  }
  set math.equation(numbering:"(1)",number-align:right)
  show footnote.entry:set text(size:9pt,font:cn)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show regex("[!-~]{48,}"):t=>t.text.clusters().chunks(13).map(c=>c.join("")).join(sym.zws)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  let with-table-notes(content)=context {
    let start=here()
    counter("cma-local-table-note").update(0)
    {
      show footnote:f=>{
        counter("cma-local-table-note").step()
        context {
          let mark=numbering("a",counter("cma-local-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<cma-local-table-note>]
        }
      }
      content
    }
    context for n in query(selector(<cma-local-table-note>).after(start).before(here())){
      plain([#super(n.value.mark) #n.value.body],fs:9pt,pitch:14.4pt)
    }
  }
  let rows(k,n)=m(k).split("\n").map(v=>v.split("｜")).filter(x=>x.len()==2 and x.first()==str(n))
  set figure(gap:5pt)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(left,c))
  show figure.caption:set text(font:cn,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  set table(stroke:(_,y)=>(top:if y==0{.8pt},bottom:if y==0{.45pt}),inset:(x:2.4pt,y:3pt),align:left+top)
  show table:set text(size:9pt,font:cn)
  show table:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  let mark=<cma-endmatter-start>
  let body-start=<cma-body-start>
  let dest=<cma-endmatter-target>
  let moving(f)=f.kind in (table,image)
  let num(f)=counter(figure.where(kind:f.kind)).at(f.location()).first()
  let caption-text(f)=[#if f.kind==table{[表]}else{[图]}#num(f)#if f.caption!=none{h(.6em); f.caption.body}]
  show ref:r=>context{
    if r.element!=none and r.element.func()==figure and moving(r.element){
      let found=query(dest).find(x=>x.value==r.element.location())
      if found!=none{link(found.location(),[#if r.element.kind==table{[表]}else{[图]} #num(r.element)])}else{r}
    }else{r}
  }
  let render-table(f,core)={
    let selected=rows("table_rules",num(f)).map(x=>x.last())
    // One native table; custom header and extra statistical separators only for a simple rectangular header.
    if selected.len()>0{
      show table:set table(stroke:(_,y)=>{
        if y==0{(top:.8pt,bottom:.45pt)}
        else if str(y) in selected{(top:.45pt)}
      })
      with-table-notes(block(width:100%,breakable:true,core))
    }else{with-table-notes(block(width:100%,breakable:true,core))}
  }
  let end-figure(f)={
    [#metadata(f.location())#dest]
    // oni-figure content is [native image/table/grid + context holding its bilingual caption/note].
    // Evaluate the trailing auxiliary content once, below the real caption/figure or table.
    let children=f.body.at("children",default:(f.body,))
    let trailing=children.len()==2 and children.first().func() in (image,table,grid,align) and children.last().func()==(context []).func()
    let core=if trailing{children.first()}else{f.body}
    let addon=if trailing{{
      set figure.caption(position:top)
      children.last()
    }}else{[]}
    // Keep both table titles above the actual table, and explanatory notes below.
    let english-title(x)={
      show block:z=>if z.body.func()!=align{
        [#if f.kind==table{[Table]}else{[Figure]} #num(f) #z.body]
      }
      x
    }
    let notes-only(x)={
      show block:z=>if z.body.func()==align{z}
      x
    }
    if f.kind==table{
      block(width:100%,sticky:true,above:10.5pt,below:5pt,{
        plain(caption-text(f),fs:9pt,pitch:14.4pt)
        plain(english-title(addon),fs:9pt,pitch:14.4pt,font:latin-serif)
      })
      render-table(f,core)
      notes-only(addon)
    }else{
      block(width:100%,{
        align(center,core)
        plain(caption-text(f),fs:9pt,pitch:14.4pt)
        plain(english-title(addon),fs:9pt,pitch:14.4pt,font:latin-serif)
        notes-only(addon)
      })
    }
    for x in rows(if f.kind==table{"table_notes"}else{"figure_notes"},num(f)){plain(x.last(),fs:9pt,pitch:14.4pt)}
  }
  note([伦理审批：],"ethics",private:true)
  [#metadata(none)#body-start]
  {
    // Queryable source figures retain their original order/labels; defer only pictures/tables.
    show figure:f=>if moving(f){pdf.artifact([#metadata(none)])}else{f}
    body
    if s("appendix")!=[]{heading(numbering:none)[附录];s("appendix")}
  }
  note([利益冲突　],"conflict",private:true)
  if not blind and s("acknowledgements")!=[]{plain([#strong[志谢　]#s("acknowledgements")])}
  note([作者贡献声明　],"contributions",private:true)
  note([数据可用性声明　],"data_availability",private:true)
  if blind{note([生成式人工智能使用情况披露　],"ai_statement_blind")}else{note([生成式人工智能使用情况披露　],"ai_statement",private:true)}
  if slots.bib_entries.len()>0 or s("bibliography") not in (none,[],[ ]){
    block(sticky:true,plain([参考文献],fs:12pt,weight:"bold",edge:center))
    let translations=m("reference_translation").split("\n").map(l=>l.split("｜")).filter(v=>v.len()==2 and v.last()!="")
    set text(size:9pt)
    let manual=slots.at("bib_manual", default: none)
    if manual not in (none,[],[ ]) { render-bib(manual,size:9pt,leading:14.4pt,entry-spacing:14.4pt) }
    if slots.bib_entries.len()>0 { oni-bib-default(entries:slots.bib_entries.map(e=>{
      let t=translations.find(v=>v.first()==e.key)
      if e.lang=="zh" and t!=none{e.insert("body",[#e.body#linebreak()#text(t.last(),font:latin-serif)])}
      e
    }),leading:14.4pt,entry-spacing:14.4pt) }
  }

  {
    show figure:f=>if moving(f){pdf.artifact([#metadata(none)])}else{f}
    s("tables")
    s("figures")
  }
  [#metadata(none)#mark]
  context{
    let before=query(mark).first().location()
    let start=query(body-start).first().location()
    let deferred=query(selector(figure).after(start).before(before)).filter(moving)
    if deferred.len()>0{
      v(12.9pt)
      for f in deferred{end-figure(f)}
    }
  }
}
