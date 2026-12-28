#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let p(x)=x not in (none,[],[ ],"",())
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let units-all=au.map(a=>a.affiliation_list).flatten()
  let units=units-all.map(u=>u.name).filter(p).dedup()
  let eu(u)={
    let x=units-all.find(a=>a.name==u and p(a.at("name_en",default:"")))
    if x!=none{x.name_en}else{""}
  }
  let author(a,en:false)={
    let n=if en{a.at("name_en",default:"")}else{a.name}
    let ids=a.affiliation_list.map(a=>a.name).filter(x=>x in units).dedup().map(x=>str(units.position(y=>y==x)+1))
    [#n#if units.len()>1 and ids.len()>0{super(ids.join(","))}]
  }
  let full(c,font:zh-serif,size:10.5pt,pitch:20.25pt,where:left,weight:"regular",style:"normal",above:0pt,below:0pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,style:style,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:pitch - size,spacing:pitch - size,justify:where==left)
    align(where,c)
  })
  set document(title:meta.title,author:au.map(a=>a.name))
  let vol=if p(g("volume")) and p(g("issue")){[第 #g("volume") 卷第 #g("issue") 期]}else{[]}
  let ven=if p(g("volume")) and p(g("issue")){[Vol. #g("volume"), No. #g("issue")]}else{[]}
  let dt=if p(g("year")) and p(g("month")){[#g("year") 年 #g("month") 月]}else{[]}
  let den=if p(g("year")) and p(g("month_en")){[#g("month_en"), #g("year")]}else{[]}
  set page(paper:"a4",margin:(left:53.85pt,right:56.7pt,top:70.9pt,bottom:76.55pt),header-ascent:2pt,footer:none,header:context{
    set text(font:zh-serif,size:9pt,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:0pt,spacing:0pt)
    let n=counter(page).get().first()
    if n==1{
      // Fixed masthead positions follow the official Word geometry.
      move(dy:43.6pt,block(width:100%,height:60pt,{
        place(top+left,dx:14.8pt,dy:0pt,vol)
        place(top+right,dx:-7pt,dy:0pt,ven)
        place(top+center,dy:2.3pt,text(font:zh-sans,size:14pt)[硅 酸 盐 学 报])
        place(top+center,dy:18.3pt,text(font:latin-serif)[JOURNAL OF THE CHINESE CERAMIC SOCIETY])
        place(top+left,dx:14pt,dy:24.8pt,dt)
        place(top+right,dx:-7pt,dy:24.8pt,den)
        place(top+center,dy:34.55pt,line(length:306pt,stroke:.5pt))
        place(top+center,dy:35.55pt,line(length:306pt,stroke:.5pt))
        place(top+center,dy:42.5pt,text("http://www.gxyb.cbpt.cnki.net"))
        if p(g("doi")){place(top+right,dy:42.5pt,box(width:190pt,align(right,[DOI: #g("doi")])))}
      }))
    }else{
      move(dy:-2.8pt,block(width:100%,{
        grid(columns:(1fr,4fr,1fr),align:(left,center,right),[· #n ·],[《硅酸盐学报》  J Chin Ceram Soc#if p(g("citation_line")){[, #g("citation_line")]}],if p(g("year")){[#g("year") 年]}else{[]})
        v(4.6pt);line(length:100%,stroke:.5pt)
      }))
    }
  })
  set text(font:zh-serif,lang:"zh",size:10.5pt,top-edge:15.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:4.75pt,spacing:4.75pt,justify:true)
  set heading(numbering:"1.1")
  show heading:set text(font:zh-sans,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(sticky:true,above:4.75pt,below:4.75pt)
  // The source has an unheaded introduction. Preserve an authored hierarchy
  // rather than produce invalid zero-prefixed subheadings.
  show heading.where(level:1):h=>context{
    let before=query(selector(heading).before(h.location())).filter(x=>x.location()!=h.location())
    let after=query(selector(heading).after(h.location())).filter(x=>x.location()!=h.location()).first(default:none)
    if before.len()==0 and repr(h.body) in ("[引言]","[绪论]","[Introduction]") and (after==none or after.level==1){
      counter(heading).update((0,))
    }else{h}
  }
  set footnote(numbering:"1")
  set footnote.entry(separator:line(length:35%,stroke:.5pt),gap:3pt,clearance:12pt)
  show footnote.entry:set text(size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.55em))
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,align(center,{
    set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    c
  }))
  show figure.where(kind:image):f=>context{
    let parts=f.body.fields().at("children",default:(f.body,))
    let panel=parts.first()
    if f.caption==none or parts.len() < 2{
      block(width:100%,above:10pt,below:10pt,{align(center,f.body);if f.caption!=none{f.caption}})
    }else{
      let tail=parts.slice(1).join()
      let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let eng={show block:b=>if b.body.func()!=align{[Fig. #no #b.body]};tail}
      let note={show block:b=>if b.body.func()==align{b};tail}
      block(width:100%,above:10pt,below:10pt,{align(center,panel);f.caption;if p(eng){full(eng,font:latin-serif,size:9pt,pitch:13pt,where:center)};note})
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
      show block:set block(breakable:true)
      block(width:100%,sticky:true,above:8pt,below:5pt,{f.caption;if p(eng){full(eng,font:latin-serif,size:9pt,pitch:13pt,where:center)}})
      align(center,t)
      note
      v(10pt)
    }
  }
  set table(align:left+top,stroke:none,inset:(x:3pt,y:3pt))
  show table:set text(font:latin-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show table:t=>{
    let head=t.children.at(0,default:none)
    if head!=none and head.func()==table.header and not t.children.any(x=>x.func()==table.hline){
      table(columns:t.columns,align:t.align,table.header(table.hline(stroke:.8pt),..head.children,table.hline(stroke:.5pt)),..t.children.slice(1),table.hline(stroke:.8pt))
    }else{t}
  }
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  let front=block(width:100%,{
    v(76pt)
    full(meta.title,font:zh-serif,size:16pt,pitch:22pt,where:center,weight:"bold",below:36.7pt)
    if au.len()>0{full(au.map(a=>author(a)).join("，"),font:zh-fangsong,size:12pt,pitch:16pt,where:center,below:8.1pt)}
    if units.len()>0{full([(#units.enumerate().map(((i,u))=>[#if units.len()>1{[#(i+1). ]}#u]).join("；"))],size:9pt,pitch:12pt,where:center,below:12.2pt)}
    if p(s("abstract")){full([#text(font:zh-sans)[摘 要：]#s("abstract")],size:9pt,pitch:12.5pt,below:12pt)}
    if meta.keywords_list.len()>0{full([#text(font:zh-sans)[关键词：]#meta.keywords_list.join("；")],size:9pt,pitch:12pt,below:3pt)}
    let codes=(("clc","中图分类号："),("document_code","文献标志码："),("article_number","文章编号：")).filter(((k,l))=>p(g(k)))
    if codes.len()>0{full(codes.map(((k,l))=>[#text(font:zh-sans,l)#g(k)]).join("    "),size:7.5pt,pitch:12pt,below:4.5pt)}
    if p(g("online_date")){full([#text(font:zh-sans)[网络出版时间：]#g("online_date")],size:7.5pt,pitch:12pt,below:4.5pt)}
  })
  let ca=au.filter(a=>a.at("corresponding",default:false))
  let first=if p(g("first_bio")){g("first_bio")}else if au.len()>0{au.first().name}else{""}
  let cor=if p(g("corresponding")){g("corresponding")}else{ca.map(a=>a.name).join("，")}
  let fe=if p(g("first_email")){g("first_email")}else if au.len()>0{au.first().at("email",default:"")}else{""}
  let ce=if p(g("corresponding_email")){g("corresponding_email")}else{ca.map(a=>a.at("email",default:"")).filter(p).join("；")}
  let cn-notes=() 
  if p(g("received")) or p(g("revised")){cn-notes.push((if p(g("received")){[收稿日期：#g("received")。]}else{[]})+ (if p(g("revised")){[ 修订日期：#g("revised")。]}else{[]}))}
  if named{
    if p(g("funding")){cn-notes.push([基金项目：#g("funding")])}
    if p(first){cn-notes.push([第一作者：#first])}
    if p(cor){cn-notes.push([通信作者：#cor])}
  }
  let en-notes=()
  if p(g("received")) or p(g("revised")){en-notes.push((if p(g("received")){[Received date: #g("received").]}else{[]})+(if p(g("revised")){[ Revised date: #g("revised").]}else{[]}))}
  if named{
    if p(g("first_bio_en")){en-notes.push([First author: #g("first_bio_en")])}
    if p(fe){en-notes.push([E-mail: #fe])}
    if p(g("corresponding_en")){en-notes.push([Correspondent author: #g("corresponding_en")])}
    if p(ce){en-notes.push([E-mail: #ce])}
  }
  let notes=block(width:100%,{
    if cn-notes.len()>0{
      line(length:35%,stroke:.5pt)
      for n in cn-notes{full(n,size:7.5pt,pitch:12pt,below:4.5pt)}
    }
    if en-notes.len()>0{
      if cn-notes.len()>0{v(12pt)}
      line(length:35%,stroke:.5pt)
      for n in en-notes{full(n,font:latin-serif,size:7.5pt,pitch:12pt,below:4.5pt)}
    }
  })
  front
  if cn-notes.len()>0 or en-notes.len()>0{place(bottom,float:true,clearance:12pt,notes)}
  v(30pt)
  s("body")
  if p(s("appendix")){{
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
  if named and p(s("acknowledgements")){full([志谢：#s("acknowledgements")],above:8pt)}
  if p(g("supplement_note")){full(g("supplement_note"),above:8pt)}
  let manual=(slots.at("bib_manual", default: none))
  if p(manual) or slots.bib_entries.len()>0{
    full([参考文献:],font:zh-sans,size:9pt,weight:"bold",above:10pt,below:10pt,sticky:true)
    set text(size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
    for e in slots.bib_entries{
      grid(columns:(2.6em,1fr),column-gutter:.35em,align:left+top,
        if e.label!=none{e.label}else{[]},{
          [#par(e.body)#if e.target!=none{label(e.target)}]
        })
    }
    if p(manual){render-bib(manual,size:7.5pt,leading:4.5pt,entry-spacing:4.5pt)}
  }
  if named and p(g("contributions")){
    full([作者贡献声明：],weight:"bold",above:12pt,below:7pt,sticky:true)
    full(g("contributions"))
  }
  if p(s("declaration")){
    full([AIGC 使用声明：],weight:"bold",above:12pt,below:7pt,sticky:true)
    full(s("declaration"))
  }
  if p(g("title_en")) or p(s("abstract-en")) or meta.keywords_en_list.len()>0{
    if p(g("title_en")){full(g("title_en"),font:latin-serif,size:12pt,pitch:16pt,where:center,weight:"bold",style:"italic",above:22pt,below:16pt,sticky:true)}
    let ena=au.filter(a=>p(a.at("name_en",default:"")))
    if ena.len()>0{full(ena.map(a=>author(a,en:true)).join(", "),font:latin-serif,size:9pt,pitch:12pt,where:center,below:12pt,sticky:true)}
    if units.any(u=>p(eu(u))){full([(#units.enumerate().filter(((i,u))=>p(eu(u))).map(((i,u))=>[#if units.len()>1{[#(i+1). ]}#eu(u)]).join("; "))],font:latin-serif,size:9pt,pitch:12pt,where:center,below:12pt,sticky:true)}
    if p(s("abstract-en")){
      full([Extended Abstract],font:latin-serif,size:10.5pt,pitch:13pt,weight:"bold",below:4pt,sticky:true)
      full(s("abstract-en"),font:latin-serif,size:9pt,pitch:13pt,sticky:meta.keywords_en_list.len()>0)
    }
    if meta.keywords_en_list.len()>0{full([#strong[Keywords] #meta.keywords_en_list.join("; ")],font:latin-serif,size:9pt,pitch:12pt,above:12pt)}
  }
}
