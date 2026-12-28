#import "/__oni__/prelude.typ": *

#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show ref: r => context {
    let target = r.element
    if target != none and target.func() == figure and r.form == "normal" and r.supplement == auto {
      let h = query(selector(heading.where(level: 1)).before(target.location())).last(default: none)
      if h != none and h.supplement == [附录] and h.numbering != none and target.numbering != none {
        let prefix = numbering(h.numbering, ..counter(heading).at(h.location()))
        let n = numbering(target.numbering, ..target.counter.at(target.location()))
        link(r.target, [#prefix#target.supplement#n])
      } else { r }
    } else { r }
  }
  let render-appendix(doc) = {
    if doc in (none, [], [ ]) { return }
    counter(heading).update(0)
    set heading(numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录" + numbering("I", ns.first()) }
      else { "附录" + numbering("I.1", ..ns) }
    }, supplement: [附录])
    let part(run) = if run.len() > 0 { context {
      let letter = numbering("A", calc.max(1, counter(heading).get().first()))
      let num(n) = letter + str(n)
      show figure.where(kind: image): set figure(numbering: "A")
      show figure.where(kind: table): set figure(numbering: "1")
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
  let p(x)=x not in (none,[],[ ],"")
  let get(k)=meta.at(k,default:none)
  let slot(k)=slots.at(k,default:[])
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let raw=au.map(a=>a.affiliation_list).flatten()
  let units=raw.map(u=>u.name).filter(p).dedup()
  let en-unit(u)={
    let hit=raw.find(a=>a.name==u and p(a.at("name_en",default:none)))
    if hit!=none{hit.name_en}
  }
  let ca=au.filter(a=>a.at("corresponding",default:false))
  
  let author(a,en:false)={
    let n=if en{a.name_en}else if a.name.match(regex("^\\p{Han}{2}$"))!=none{a.name.clusters().join("　")}else{a.name}
    let ids=a.affiliation_list.map(x=>x.name).filter(x=>x in units).dedup().map(x=>str(units.position(y=>x==y)+1))
    let star=if a in ca{"*"}else{""}
    [#n#if p(star) or (units.len()>1 and ids.len()>0){super((if units.len()>1{ids.join(",")}else{""})+star)}]
  }
  let full(w,font:zh-serif,size:10.5pt,pitch:15.6pt,where:left,weight:"regular",above:0pt,below:0pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:pitch - size,spacing:pitch - size,justify:where==left)
    align(where,w)
  })
  set document(title:meta.title,author:au.map(a=>a.name))
  let head-title=meta.title
  let vol=if p(get("volume")) and p(get("issue")){[第#get("volume")卷　第#get("issue")期]}else{[]}
  let vol-en=if p(get("volume")) and p(get("issue")){[Vol.#get("volume") No.#get("issue")]}else{[]}
  let date=if p(get("year")) and p(get("month")){[#get("year")年#get("month")月]}else{[]}
  let date-en=if p(get("year")) and p(get("month_en")){[#get("month_en"), #get("year")]}else{[]}
  let frame=(width:595.22pt,height:842pt,margin:(x:56.7pt,top:84pt,bottom:67pt),header:context{
    set text(font:zh-serif,size:9pt,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:0pt,spacing:0pt)
    let n=counter(page).get().first()
    let start=meta.at("page_start",default:1)
    let pg=calc.max(1,start)+n - 1
    let vol=if p(get("year")) or p(get("volume")) or p(get("issue")){[#if p(get("year")){get("year")}#if p(get("volume")){[, #get("volume")]}#if p(get("issue")){[ (#get("issue"))]}#if p(get("page_range")){[: #get("page_range")]}]}else{[]}
    move(dy:-2.6pt,block(width:100%,{
      if n==1{
        grid(columns:(1fr,auto),align:(left,right),[植物生态学报　#vol],if p(get("doi")){[DOI: #get("doi")]}else{[]})
        v(4.7pt)
        grid(columns:(1fr,auto),align:(left,right),text(font:latin-serif,style:"italic",weight:"bold")[Chinese Journal of Plant Ecology],if p(get("cstr")){[CSTR: #get("cstr")]}else{[]})
      }else if calc.rem(pg,2)==0{
        grid(columns:(auto,1fr),column-gutter:12pt,align:(left,left),[#pg],[植物生态学报 #text(font:latin-serif,style:"italic")[Chinese Journal of Plant Ecology]　#vol])
      }else{
        let prefix=if named and au.len()>0{[#au.first().name#if au.len()>1{[等]}: ]}else{[]}
        let chars=head-title.clusters()
        let count=calc.min(chars.len(),38)
        let candidate(k)=[#prefix#chars.slice(0,k).join()#if k < chars.len(){[…]}]
        while count>1 and measure(candidate(count)).width>398pt{count -= 1}
        grid(columns:(1fr,auto),align:(center,right),candidate(count),[#pg])
      }
    }))
  },header-ascent:2pt,footer:context{
    set text(font:latin-serif,size:9pt,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt)
    let n=counter(page).get().first()
    if n>1{if calc.rem(meta.at("page_start",default:1)+n - 1,2)==0{align(left,[https://www.plant-ecology.com])}else if p(get("doi")){align(right,[DOI: #get("doi")])}}
  })
  set page(..frame,columns:2)
  set columns(gutter:22.5pt)
  set text(font:zh-serif,lang:"zh",size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.9pt,spacing:5.9pt,justify:true)
  set footnote(numbering:"1")
  set footnote.entry(separator:line(length:35%,stroke:.5pt),gap:3pt,clearance:12pt)
  show footnote.entry:set text(size:7.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  
  let front=block(width:100%,{
    v(38pt)
    full(meta.title,font:zh-sans,size:22pt,pitch:26pt,where:left,weight:"bold",below:10pt)
    if au.len()>0{full(au.map(a=>author(a)).join("  "),font:zh-fangsong,size:14pt,pitch:18pt,where:left,below:5pt)}
    if units.len()>0{full(units.enumerate().map(((i,u))=>[#if units.len()>1{super(str(i+1))}#u]).join("; "),size:7.5pt,pitch:12pt,where:left,below:9pt)}
    if p(slot("abstract")){full([#text(font:zh-sans)[摘 要　]#slot("abstract")],size:9pt,pitch:14.6pt,below:3pt)}
    if meta.keywords_list.len()>0{full([#text(font:zh-sans)[关键词　]#meta.keywords_list.join("; ")],size:9pt,pitch:14.6pt,below:5pt)}
    if named and p(get("citation_zh")){full(get("citation_zh"),size:8pt,pitch:12pt,above:10pt,below:10pt)}
    if p(get("title_en")){full(get("title_en"),font:latin-serif,size:14pt,pitch:17pt,where:left,weight:"bold",above:16pt,below:8pt)}
    let ena=au.filter(a=>p(a.at("name_en",default:none)))
    if ena.len()>0{full(ena.map(a=>author(a,en:true)).join(", "),font:latin-serif,size:10.5pt,pitch:15pt,where:left,below:4pt)}
    if units.any(u=>p(en-unit(u))){full(units.enumerate().filter(((i,u))=>p(en-unit(u))).map(((i,u))=>[#if units.len()>1{super(str(i+1))}#en-unit(u)]).join("; "),font:latin-serif,size:7.5pt,pitch:12pt,where:left,below:5pt)}
    if p(slot("abstract-en")){full([#strong[Abstract]#linebreak()#slot("abstract-en")],font:latin-serif,size:10.5pt,pitch:14.5pt,below:3pt)}
    if meta.keywords_en_list.len()>0{full([#strong[Key words]　#meta.keywords_en_list.join("; ")],font:latin-serif,size:9pt,pitch:13.5pt)}
    if named and p(get("citation_en")){full(get("citation_en"),font:latin-serif,size:9pt,pitch:12pt,above:10pt,below:5pt)}
  })
  let notes=block(width:100%,{
    let dates=(("received","收稿日期Received: "),("accepted","接受日期Accepted: ")).filter(((k,s))=>p(get(k)))
    if dates.len()>0{full(dates.map(((k,s))=>[#s#get(k)]).join(" "),size:7.5pt,pitch:12pt)}
    if named and p(get("funding")){full([基金项目: #get("funding")#if p(get("funding_en")){[. Supported by #get("funding_en")]}],size:7.5pt,pitch:12pt)}
    if named and p(get("first_contact")){full([第一作者 First author: #get("first_contact")],size:7.5pt,pitch:12pt)}
    if named{let contact=if p(get("contact")){get("contact")}else{ca.filter(a=>p(a.at("email",default:none))).map(a=>[#a.name E-mail: #a.email]).join("; ")};if p(contact){full([\* 通信作者 Author for correspondence. #contact],size:7.5pt,pitch:12pt)}}
  })
  let body=slot("body")
  set heading(numbering:(..a)=>{
    let n=a.pos()
    n.map(str).join(".")
  })
  show heading:set block(sticky:true,above:5.5pt,below:5.5pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set text(font:zh-sans,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(font:zh-sans,size:12pt,weight:"regular")
  show heading.where(level:1):set block(above:8pt,below:6pt)
  show heading.where(level:3):set text(font:zh-sans,size:10.5pt,weight:"regular")
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:9pt,weight:"regular")
  show figure.caption.where(kind:table):set text(font:zh-serif,weight:"regular")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,align(left,c))
  show figure.where(kind:image):f=>context{
    let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
    show block.where(above:.35em):b=>if b.body.func()==align{
      block(width:100%,above:3pt,below:0pt,b.body)
    }else{
      full([Fig. #no #b.body],font:latin-serif,size:9pt,pitch:13pt,where:left,above:3pt)
    }
    f
  }
  show figure.where(kind:table):f=>context{
    let parts=f.body.fields().at("children",default:(f.body,))
    let t=parts.first()
    if f.caption==none or t.func()!=table{f}
    else{
      let tail=parts.slice(1).join()
      let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let eng={show block:b=>if b.body.func()!=align{[Table #no #b.body]};tail}
      let note={show block:b=>if b.body.func()==align{b};tail}
      let head=block(width:100%,sticky:true,above:7pt,below:5pt,{f.caption;if eng!=[]{full(eng,font:latin-serif,size:9pt,pitch:13pt,where:left)}})
      if f.scope=="parent" and f.placement!=none{place(top,scope:"parent",float:true,clearance:6pt,block(width:100%,breakable:false,{head;t;note}))}
      else{show block:set block(breakable:true);head;t;note;v(7pt)}
    }
  }
  set table(stroke:none,align:left+top,inset:(x:2.3pt,y:2pt))
  show table:set text(size:7.5pt)
  show table:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show table:t=>{
    let h=t.children.at(0,default:none)
    if h!=none and h.func()==table.header and not t.children.any(x=>x.func()==table.hline){
      table(columns:t.columns,align:t.align,table.header(table.hline(stroke:.75pt),..h.children,table.hline(stroke:.5pt)),..t.children.slice(1),table.hline(stroke:.75pt))
    }else{t}
  }
  set math.equation(numbering:"(1)",number-align:end)
  let main()={
    body
    if p(slot("appendix")){render-appendix(slot("appendix"))}
    if named and p(slot("acknowledgements")){heading(numbering:none)[致谢];slot("acknowledgements")}
    let bib=slot("bibliography")
    if p(bib){block(width:100%,sticky:true,above:8pt,below:5pt,align(left,text(font:zh-sans,size:10.5pt)[参考文献]));set par(hanging-indent:12pt);render-bib(bib,size:9pt,leading:5.5pt,entry-spacing:5.5pt,hanging-indent:12pt)}
  }
  context{
    let has-notes=measure(notes,width:481.8pt).height> 0pt
    if measure(front,width:481.8pt).height+measure(notes,width:481.8pt).height < 620pt{
      place(top,scope:"parent",float:true,clearance:8pt,front)
      if has-notes{place(bottom,scope:"parent",float:true,clearance:12pt,block(width:100%,{line(length:38%,stroke:.5pt);notes}))}
      main()
    }else{
      set page(..frame,columns:1)
      if has-notes{place(bottom,float:true,clearance:12pt,block(width:100%,{line(length:38%,stroke:.5pt);notes}))}
      front
      set page(..frame,columns:2)
      main()
    }
  }
}
