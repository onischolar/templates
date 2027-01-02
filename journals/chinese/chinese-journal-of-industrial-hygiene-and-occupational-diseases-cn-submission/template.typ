#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default, render-bib
#let oni-template(meta:(:),slots:(:))={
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
      if txt not in ("",none){plain([#if us.len()>1{[#(i+1). ]}#txt],font:if en{latin-serif}else{cn},style:if en{"italic"}else{"normal"})}
    }
    note(if en{[Corresponding author: ]}else{[通信作者：]},if en{"correspondence_en"}else{"correspondence"},en:en,private:true)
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
  show: oni-figures.with(translated: (image: [Figure], table: [Table]))
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:20mm,y:20mm),header:none,footer:none)
  set text(font:cn,size:10.5pt,top-edge:1em,bottom-edge:0pt,lang:"zh")
  set par(leading:12.9pt,spacing:12.9pt,first-line-indent:(amount:21pt,all:true),justify:true)
  plain(meta.title,fs:16pt,pitch:31.2pt,weight:"bold")
  bylines()
  note([DOI: ],"doi",private:true)
  abstract()
  if meta.keywords_list.len()>0{plain([#strong[关键词：]#meta.keywords_list.join("；")])}
  note([基金项目：],"funding",private:true)
  note([临床试验注册：],"registration",private:true)
  if m("title_en")!=""{v(8pt);plain(m("title_en"),fs:16pt,pitch:31.2pt,font:latin-serif,weight:"bold")}
  bylines(en:true)
  abstract(en:true)
  if meta.keywords_en_list.len()>0{plain([#strong[【Key words】] #meta.keywords_en_list.join("; ")],font:latin-serif+zh-serif)}
  note([Fund programs: ],"funding_en",en:true,private:true)
  note([Trial registration: ],"registration_en",en:true,private:true)
  if s("abstract")!=[] or s("abstract-en")!=[]{v(10.5pt)}
  let body=slots.at("body", default: [])
  let f=body.at("children",default:(body,)).find(x=>x.func()==heading and x.depth==1)
  let intro=f!=none and f.body in ([前言],[绪论],[引言],[Introduction])
  set heading(numbering:(..c)=>{
    let d=c.pos()
    if d.len()==1{
      let n = if intro { d.first() - 1 } else { d.first() }
      if n == 0 { [] } else { numbering("一、",n) }
    }
    else if d.len()==2{numbering("1.",d.last())}
    else if d.len()==3{numbering("（1）",d.last())}
    else{numbering("①",d.last())}
  })
  show heading:t=>context{
    let num=if t.numbering==none{[]}else{numbering(t.numbering,..counter(heading).at(t.location()))}
    if not (intro and t.depth==1 and t.body==f.body){
      block(sticky:true,above:if t.depth==1{8pt}else{4.5pt},below:3pt,
        plain([#if num!=[]{[#num#h(.7em)]}#t.body],fs:if t.depth==1{12pt}else{10.5pt},
          weight:"bold",edge:left))
    }
  }
  set math.equation(numbering:"(1)",number-align:right)
  show footnote.entry:set text(size:9pt,font:cn)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  set figure(gap: 6pt)
  set figure.caption(separator: h(.5em))
  show figure.caption: set align(left)
  show figure.caption: set block(width: 100%, sticky: true)
  show figure.caption: set text(font: cn, size: 9pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt)
  show figure: set block(above: 6pt, below: 6pt)
  set table(align: left + top)
  show table.cell: set text(size: 9pt, font: cn)
  show table.cell: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt)
  note([伦理审批：],"ethics")
  note([知情同意：],"consent")
  body
  if s("appendix")!=[]{{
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
  note([利益冲突　],"conflict",private:true)
  if not blind and s("acknowledgements")!=[]{plain([#strong[志谢　]#s("acknowledgements")])}
  note([作者贡献声明　],"contributions",private:true)
  note([数据可用性声明　],"data_availability",private:true)
  if blind{note([AI技术声明　],"ai_statement_blind")}else{note([AI技术声明　],"ai_statement",private:true)}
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
}
