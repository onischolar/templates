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
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let ok(x)=x not in (none,[],[ ],"",())
  let a=if meta.is_blind{()}else{meta.authors}
  let au=a.map(x=>x.affiliation_list).flatten()
  let units=au.map(u=>u.name).filter(ok).dedup()
  let tr(u)=au.find(x=>x.name==u and ok(x.at("name_en",default:none)))
  let num(u)=str(units.position(x=>x==u)+1)
  let names(en:false)=a.map(x=>{
    let name=x.at(if en{"name_en"}else{"name"},default:"")
    let ids=x.affiliation_list.map(u=>u.name).filter(u=>u in units and (not en or tr(u)!=none)).dedup().map(num)
    if ok(name){[#name#if ids.len()>0{super(ids.join(","))}#if x.at("corresponding",default:false){super("*")}]}
  }).filter(ok).join(if en{"  "}else{"　"})
  let ads(en:false)=units.filter(u=>not en or tr(u)!=none).map(u=>[
    #num(u) #if en{tr(u).name_en}else{u}
  ]).join(linebreak())
  let blue=rgb("#1575a7")
  let cats=(strategy:("战略与决策研究","Strategy & Policy Decision Research"),
    policy:("政策与管理研究","Policy & Management Research"),discipline:("学科发展","Disciplinary Development"),
    society:("科技与社会","S & T and Society"),think:("智库研究","Think Tank Research"),
    focus:("科学观察","Scientific Focus"),special:("重大专题","Major Topics"),other:("",""))
  let cat=cats.at(g("article_type"),default:cats.policy)
  let row(c,size:10pt,font:zh-serif,weight:"regular",color:black,pos:left,above:0pt,below:0pt,sticky:false,pitch:19.5pt)=if ok(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:size,weight:weight,fill:color,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(3pt,pitch - size),spacing:5pt,justify:pos==left)
      align(pos,c)
    })
  }
  set document(title:meta.title,author:a.map(x=>x.name))
  set page(width:210mm,height:285mm,margin:(x:17mm,top:29mm,bottom:21mm),columns:2,numbering:"1",
    number-align:center+bottom,header:context{
      if counter(page).get().first()>1{
        set text(font:zh-sans,size:8pt,fill:blue)
        if calc.odd(counter(page).get().first()){align(left,cat.first())}
        else{align(right,meta.title)}
        line(length:100%,stroke:.5pt+blue)
      }
    },footer:context{
      let n=counter(page).get().first()
      align(if calc.odd(n){left}else{right},text(font:latin-serif,size:8pt)[#n])
    })
  set columns(gutter:15pt)
  set text(font:zh-serif,size:10pt,lang:"zh",top-edge:10pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:9.5pt,spacing:9.5pt,justify:true)
  place(top,scope:"parent",float:true,clearance:12pt,block(width:100%,{
    row(cat.first(),size:10.5pt,font:zh-sans,color:blue,pitch:13pt,sticky:true)
    row(cat.last(),size:8pt,font:latin-serif,color:blue,pitch:10pt)
    row(meta.title,size:30pt,font:zh-strong,weight:"bold",color:blue,pos:center,
      pitch:37pt,above:28pt,below:28pt,sticky:true)
    row(names(),size:10pt,font:zh-strong,pos:center,pitch:15.5pt,sticky:true)
    row(ads(),size:10pt,font:zh-sans,pos:center,pitch:15.5pt,below:10pt)
    if ok(s("abstract")){row([#text(font:zh-strong,fill:blue)[摘要　]#s("abstract")],size:9.5pt,pitch:17pt)}
    if meta.keywords_list.len()>0{row([#text(font:zh-strong,fill:blue)[关键词　]#meta.keywords_list.join("，")],size:9.5pt,pitch:17pt,above:6pt)}
  }))
  if not meta.is_blind{
    let notes={
      if ok(g("funding")){row([*资助项目：*#g("funding")],size:8pt,pitch:12.5pt)}
      if ok(g("corresponding")){row([*通信作者：*#g("corresponding")],size:8pt,pitch:12.5pt)}
      if ok(g("contact")){row([*联系方式：*#g("contact")],size:8pt,pitch:12.5pt)}
    }
    if ok(notes){place(bottom,scope:"parent",float:true,clearance:8pt,block(width:100%,{
      line(length:35%,stroke:.5pt);notes
    }))}
  }
  let hnum(..ns)={let n=ns.pos();if n.len()<=3{numbering("1.1",..n)}else{[(#n.last())]}}
  set heading(numbering:hnum)
  show heading:set text(font:zh-sans,size:10pt,fill:blue)
  show heading.where(level:1):set text(font:zh-strong,size:12pt)
  show heading.where(level:4):set text(font:zh-serif,fill:black)
  show heading:set par(first-line-indent:0pt,leading:9pt,spacing:9pt,justify:false)
  show heading:set block(above:9pt,below:9pt,sticky:true)
  show heading.where(level:1):it=>if it.body in ([引言],[Introduction]){counter(heading).update(0)}else{it}
  set figure(numbering:"1",gap:6pt)
  show figure:set block(above:12pt,below:12pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-sans,fill:blue,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show figure.caption:set align(center)
  set table(align:left+top,inset:(x:3pt,y:2pt))
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  set footnote(numbering:"①")
  show footnote.entry:set text(font:zh-serif,size:8pt)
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
  if not meta.is_blind and ok(s("acknowledgements")){row([致谢],font:zh-strong,color:blue,sticky:true);s("acknowledgements")}
  if ok(s("bibliography")) or slots.at("bib_entries",default:()).len()>0{
    row([参考文献],size:10pt,font:zh-strong,color:blue,pos:center,above:12pt,below:8pt,sticky:true)
    {
      set par(justify:false)
      render-bib(s("bibliography"),size:9pt,leading:7.3pt,hanging-indent:1.5em)
    }
  }
  let tail=(ok(g("title_en")) or ok(s("abstract-en")) or meta.keywords_en_list.len()>0 or
    (not meta.is_blind and (ok(g("first_bio")) or ok(g("first_bio_en")) or ok(g("cor_bio")) or ok(g("cor_bio_en")))))
  if tail{
    page(columns:1,{
      row(g("title_en"),size:15pt,font:latin-serif,weight:"bold",color:blue,pos:center,
        pitch:23.5pt,above:12pt,below:32pt,sticky:true)
      row(names(en:true),size:9pt,font:latin-serif,pos:center,pitch:15.5pt,sticky:true)
      row(ads(en:true),size:9pt,font:latin-serif,pos:center,pitch:17pt,below:12pt)
      if ok(s("abstract-en")){row([#text(fill:blue,weight:"bold")[Abstract　]#s("abstract-en")],size:9.5pt,font:latin-serif,pitch:16.5pt)}
      if meta.keywords_en_list.len()>0{row([#text(fill:blue,weight:"bold")[Keywords　]#meta.keywords_en_list.join("; ")],size:9.5pt,font:latin-serif,pitch:16.5pt,above:7pt)}
      if not meta.is_blind{
        row(g("first_bio"),font:zh-serif,size:9pt,above:16pt,pitch:16pt)
        row(g("first_bio_en"),font:latin-serif,size:9pt,pitch:16pt)
        row(g("cor_bio"),font:zh-serif,size:9pt,above:10pt,pitch:16pt)
        row(g("cor_bio_en"),font:latin-serif,size:9pt,pitch:16pt)
      }
    })
  }
}
