#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let meta = if meta.is_blind { meta + (ai_disclosure: meta.at("ai_disclosure_blind", default: "")) } else { meta }
  show:oni-academic-defaults
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(k)=s(k) not in (none,[])
  let face=zh-serif+latin-serif
  let size=10.5pt
  let pitch=18pt
  let lead=pitch - size
  let width=415.3pt
  let row(c,fs:size,font:face,weight:"regular",where:left,gap:lead,indent:0pt)=if c not in (none,[],""){
    block(width:100%,above:gap,below:gap,{
      set text(font:font,size:fs,weight:weight,top-edge:fs,bottom-edge:0pt)
      set par(leading:if fs==21pt{15pt}else{calc.max(.24*fs,pitch - fs)},spacing:lead,first-line-indent:(amount:indent,all:true),justify:where==left)
      align(where,c)
    })
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:90pt,y:90pt),header:none,numbering:"1",footer-descent:12mm)
  set text(font:face,size:size,lang:"zh",top-edge:size,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  set footnote(numbering:"①")
  set footnote.entry(separator:line(length:36mm,stroke:.4pt),clearance:8pt,indent:0pt)
  show footnote.entry:set text(font:face,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:true)
  let nfmt(..ns)={
    let a=ns.pos()
    let n=a.last()
    if a.len()==1{[#numbering("一",n)、]}
    else if a.len()==2{[（#numbering("一",n)）]}
    else if a.len()==3{[#n. ]}
    else{[（#n）]}
  }
  set heading(numbering:nfmt)
  show heading:h=>context{
    let n=if h.numbering==none{[]}else{numbering(h.numbering,..counter(heading).at(h.location()))}
    block(width:100%,above:lead,below:lead,sticky:true,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead)
      align(if h.level==1{center}else{left},text(font:zh-sans,size:if h.level==1{12pt}else{size},weight:"bold",[#n#h.body]))
    })
  }
  row(meta.title,fs:21pt,font:zh-sans,where:center,gap:12pt)
  if g("subtitle")!=""{row([——#g("subtitle")],fs:14pt,font:zh-sans,where:center,gap:10pt)}
  v(12pt)
  if has("abstract"){row([【摘 要】#s("abstract")],font:zh-sans,gap:0pt)}
  if meta.keywords_list.len()>0{row([【关键词】#meta.keywords_list.join("　")],font:zh-sans,gap:lead)}
  v(8pt)
  set figure(numbering:"1",gap:5pt)
  set figure.caption(separator:h(.6em))
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set block(above:pitch,below:pitch)
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,above:0pt,below:0pt,align(center,{
    set text(font:face,size:9pt,weight:"bold")
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    c
  }))
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  show figure.where(kind:table):f=>context{
    set table(align:left+top,inset:(x:3pt,y:2.5pt),stroke:(_,y)=>(bottom:if y==0{.5pt}))
    show table:set text(size:9pt)
    show table.cell:set par(first-line-indent:0pt,leading:2.5pt,spacing:2.5pt,justify:false)
    let kids=f.body.fields().at("children",default:(f.body,))
    let t=kids.first()
    if t.func()!=table or f.caption==none{f}else{
      let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let start=label("audit-table-start-"+str(no))
      let same=t.columns.all(x=>x==auto)
      let tw=if same{width}else{measure(t,width:width).width}
      show table.cell:c=>context{
        let head=c.y==0
        let first=query(start).at(0,default:none)
        let first=if first==none{f.location().position()}else{first.location().position()}
        let continued=head and here().page()>first.page
        let title=block(width:tw,sticky:true,above:0pt,below:4pt,align(left,text([续表],font:face,size:9pt)))
        let extra=if continued{measure(title,width:tw).height+7pt}else{0pt}
        block(width:if same{tw*c.colspan/t.columns.len()}else{auto},above:0pt,below:0pt,{
          if head and c.x==0{
            if continued{place(top+left,pdf.artifact(title))}
            place(top+left,dy:extra - 2pt,pdf.artifact(line(length:tw,stroke:.75pt)))
          }
          if continued{v(extra,weak:false)}
          c
        })
      }
      block(width:100%,breakable:true,above:pitch,below:pitch,{
        [#metadata(none)#start]
        f.caption
        v(5pt,weak:true)
        f.body
      })
    }
  }

  let fragments=g("ai_fragments").split("
").filter(x=>x!="").dedup()
  let mark-red(parts,c)={
    if parts.len()==0{c}else{
      let phrase=parts.first()
      show phrase:set text(fill:red)
      mark-red(parts.slice(1),c)
    }
  }
  mark-red(fragments,s("body"))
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
  if has("appendix"){render-appendix(s("appendix"),bare:{heading(numbering:none)[附录]},transform:x=>mark-red(fragments,x))}
  if has("bibliography") or slots.bib_entries.len()>0{
    block(sticky:true,row([参考文献],font:zh-sans,weight:"bold",where:center))
    render-bib(s("bibliography"),size:9pt,leading:5pt,entry-spacing:5pt,hanging-indent:18pt)
  }
  if g("title_en")!="" or has("abstract-en") or meta.keywords_en_list.len()>0{
    v(pitch)
    if g("title_en")!=""{block(sticky:true,row(g("title_en"),fs:14pt,font:latin-serif,weight:"bold",where:center,gap:7pt))}
    if has("abstract-en"){row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join(", ")],font:latin-serif)}
  }
  if g("submission_declaration")!=""{
    block(sticky:true,row([投稿声明],font:zh-sans,weight:"bold"))
    row(g("submission_declaration"))
  }
  if g("ai_disclosure")!=""{
    block(sticky:true,row([AI使用说明],font:zh-sans,weight:"bold"))
    row(g("ai_disclosure"))
  }
  if authors.len()>0{
    // Only the named working copy includes the data to enter into the
    // submission system; the actual anonymous upload omits this sheet.
    pagebreak(weak:true)
    row([作者信息（投稿系统填写）],fs:14pt,font:zh-sans,weight:"bold",where:center)
    let addresses=g("postal_addresses").split("
")
    let codes=g("postal_codes").split("
")
    let phones=g("phones").split("
")
    for (i,a) in authors.enumerate(){
      let zh=a.affiliation_list.map(u=>u.name).dedup()
      let en=a.affiliation_list.map(u=>u.at("name_en",default:"")).filter(v=>v not in (none,"")).dedup()
      row([#strong[姓名：]#a.name#if a.at("name_en",default:"") not in (none,""){[（#a.name_en）]}])
      if zh.len()>0{row([#strong[单位：]#zh.join("；")])}
      if en.len()>0{row([#strong[Affiliation: ]#en.join("; ")],font:latin-serif)}
      if addresses.at(i,default:"")!=""{row([#strong[通讯地址：]#addresses.at(i)])}
      if codes.at(i,default:"")!=""{row([#strong[邮政编码：]#codes.at(i)])}
      if phones.at(i,default:"")!=""{row([#strong[联系电话：]#phones.at(i)])}
      if a.at("email",default:"") not in (none,""){row([#strong[电子信箱：]#a.email])}
    }
    if g("funding")!=""{row([#strong[基金项目：]#g("funding")])}
    if has("acknowledgements"){row([#strong[致谢：]#s("acknowledgements")])}
  }
}
