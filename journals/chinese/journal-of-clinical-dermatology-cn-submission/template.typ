#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let g(k)={let x=meta.at(k,default:"");if x==none{""}else{x}}
  let sl(k)=slots.at(k,default:[])
  let ok(x)=x not in (none,[],"",[ ])
  let all=authors.map(a=>a.affiliation_list).flatten()
  let units=all.map(u=>u.name).filter(ok).dedup()
  let translated(u)=all.find(x=>x.name==u and ok(x.at("name_en",default:none)))
  let num(u)=str(units.position(x=>x==u)+1)
  let names(en:false)=authors.map(a=>{
    let name=a.at(if en{"name_en"}else{"name"},default:"")
    let idx=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not en or translated(u)!=none)).dedup().map(num)
    if ok(name){[#name#if units.len()>1 and idx.len()>0{super(idx.join(","))}]}
  }).filter(ok).join(", ")
  let addresses(en:false)={
    let items=units.filter(u=>not en or translated(u)!=none).map(u=>[
      #if units.len()>1{[#num(u). ]}#if en{translated(u).name_en}else{u}
    ])
    if items.len()>0{[(#items.join(if en{[; ]}else{[；]}))]}
  }
  let row(c,fs:10.5pt,pitch:15pt,font:zh-serif,weight:"regular",at:left,style:"normal",above:0pt,below:0pt)=if ok(c){
    block(width:100%,breakable:true,above:above,below:below,{
      set text(font:font,size:fs,weight:weight,style:style,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:pitch - fs,spacing:pitch - fs,justify:at==left)
      align(at,c)
    })
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  let frame=(width:210mm,height:291mm,margin:(top:75pt,bottom:66pt,x:57pt),header:context{
    set text(font:zh-serif,size:7.3pt)
    set par(first-line-indent:0pt)
    grid(columns:(1fr,2fr,1fr),align:(left,center,right),[临床皮肤科杂志],text(font:latin-serif)[J Clin Dermatol],counter(page).display())
    line(length:100%,stroke:.5pt)
  },header-ascent:15%,footer:none,numbering:none)
  set page(..frame,columns:2)
  set columns(gutter:13pt)
  set text(font:zh-serif,size:9.7pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:19.4pt,all:true),leading:5.3pt,spacing:5.3pt,justify:true)
  show raw:set text(font:mono-stack,size:.9em)
  show raw.where(block:true):oni-raw-block
  show link:set text(fill:black)
  let notes()={
    if not blind{
      if ok(g("doi")){row([DOI：#g("doi")],fs:7.3pt,pitch:13.2pt)}
      if ok(g("funding")){row([基金项目：#g("funding")],fs:7.3pt,pitch:13.2pt)}
      if ok(g("corresponding_bio")){row([通信作者：#g("corresponding_bio")],fs:7.3pt,pitch:13.2pt)}
      if ok(g("received_date")){row([收稿日期：#g("received_date")],fs:7.3pt,pitch:13.2pt)}
    }
  }
  let front()={
    block(width:80%,breakable:true,{
      row(meta.title,fs:19.7pt,pitch:26.2pt,font:zh-serif,at:left,above:22pt,below:10pt)
      row(names(),fs:9.7pt,pitch:15pt,font:zh-kai,at:left)
      row(addresses(),fs:9.7pt,pitch:15pt,font:zh-kai,at:left,below:8pt)
      if ok(sl("abstract")){row([#strong[【摘要】]#sl("abstract")],fs:8.2pt,pitch:13.1pt)}
      if ok(g("trial_registration")){row([#strong[临床试验注册：]#g("trial_registration")],fs:8.2pt,pitch:13.1pt)}
      if meta.keywords_list.len()>0{row([#strong[【关键词】]#meta.keywords_list.join("；")],fs:8.2pt,pitch:13.1pt)}
      if ok(g("classification")){row([#strong[【中图分类号】]#g("classification")],fs:8.2pt,pitch:13.1pt)}
      row(g("title_en"),fs:8.2pt,pitch:13.1pt,font:latin-serif,weight:"bold",at:left,above:10pt)
      row(names(en:true),fs:8.2pt,pitch:13.1pt,font:latin-serif,at:left,style:"italic")
      row(addresses(en:true),fs:8.2pt,pitch:13.1pt,font:latin-serif,at:left,style:"italic")
      if not blind and ok(g("funding_en")){row([#strong[Funding: ]#g("funding_en")],fs:8.2pt,pitch:13.1pt,font:latin-serif)}
      if not blind and ok(g("corresponding_en")){row([#strong[Corresponding author: ]#g("corresponding_en")],fs:8.2pt,pitch:13.1pt,font:latin-serif)}
      if ok(sl("abstract-en")){row([#strong[【Abstract】]#sl("abstract-en")],fs:8.2pt,pitch:13.1pt,font:latin-serif)}
      if ok(g("trial_registration_en")){row([#strong[Trial registration: ]#g("trial_registration_en")],fs:8.2pt,pitch:13.1pt,font:latin-serif)}
      if meta.keywords_en_list.len()>0{row([#strong[【Key words】]#meta.keywords_en_list.join("; ")],fs:8.2pt,pitch:13.1pt,font:latin-serif)}
    })
  }
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,size:9.7pt,weight:"regular")
  show heading.where(level:2):set text(size:9.7pt)
  show heading.where(level:3):set text(font:zh-serif,size:9.7pt)
  show heading:set par(first-line-indent:0pt,leading:5.3pt,spacing:5.3pt,justify:false)
  show heading:set block(sticky:true,above:7.8pt,below:7.8pt)
  show heading.where(level:2):set block(above:5.1pt,below:5.1pt)
  show heading.where(level:3):set block(above:5.1pt,below:5.1pt)
  set math.equation(numbering:"(1)",number-align:right)
  show figure.where(kind:image):set figure(supplement:[图],gap:2pt)
  show figure.where(kind:table):set figure(supplement:[表],gap:5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:5.1pt,below:5.1pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:7.3pt)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
  show figure.caption:set align(center)
  show figure.where(kind:table):set text(font:zh-strong,size:7.3pt)
  set table(stroke:none,align:center+top,inset:(x:3pt,y:2pt))
  show table.cell:set text(font:zh-serif,size:7.3pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show table:t=>{
    let h=t.children.at(0,default:none)
    if h!=none and h.func()==table.header and not h.children.any(x=>x.func()==table.hline or x.func()==table.vline) and not t.children.any(x=>x.func()==table.hline or x.func()==table.vline){
      table(columns:t.columns,align:t.at("align",default:center+top),inset:t.at("inset",default:(x:3pt,y:2pt)),stroke:none,
        table.header(table.hline(stroke:.8pt),..h.children,table.hline(stroke:.5pt)),
        ..t.children.slice(1),table.hline(stroke:.8pt))
    }else{t}
  }
  let main={
    sl("body")
    if not blind and ok(g("ethics")){row([#strong[伦理审批：]#g("ethics")],fs:9.7pt,pitch:15pt)}
    if ok(g("conflict")){row([#strong[利益冲突：]#g("conflict")],fs:9.7pt,pitch:15pt)}
    if ok(sl("appendix")){{
      let ap-content=sl("appendix")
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
    if not blind and ok(sl("acknowledgements")){row([#strong[致谢：]#sl("acknowledgements")],fs:9.7pt,pitch:15pt)}
    if ok(sl("bibliography")){
      block(sticky:true,row([参 考 文 献],fs:8.2pt,pitch:13.1pt,font:zh-strong,at:center,above:7.8pt))
      render-bib(sl("bibliography"),size:7.3pt,leading:5.8pt,hanging-indent:16pt)
    }
  }
  context{
    if measure(front(),width:481.2pt).height+measure(notes(),width:481.2pt).height>630pt{
      set page(..frame,columns:1)
      front()
      if ok(notes()){notes()}
      set page(..frame,columns:2)
      main
    }else{
      place(top,scope:"parent",float:true,clearance:7.8pt,front())
      if ok(notes()){place(bottom,scope:"parent",float:true,clearance:6pt,notes())}
      main
    }
  }
}
