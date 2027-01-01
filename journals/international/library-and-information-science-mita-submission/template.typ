#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults.with(quote-inset:(left:2em))
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let part=g("document_part",d:"complete")
  let authors=if meta.is_blind{()}else{meta.authors}
  let jp-font=latin-text.slice(0,2)+cjk-faces.ja.serif+latin-serif
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:3cm,numbering:none)
  set text(font:jp-font,size:10.5pt,lang:"ja",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:1em,all:true),leading:6.25pt,spacing:6.25pt,justify:true)
  set heading(numbering:(..n)=>numbering(("I．","A．","1．","a．").at(calc.min(n.pos().len()-1,3)),n.pos().last()),supplement:[節])
  show heading:set text(size:10.5pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:16.75pt,below:0pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set block(above:16.75pt,below:16.75pt,sticky:true)
  show heading.where(level:4):set block(above:0pt,below:0pt,sticky:true)
  set figure(gap:5pt,numbering:"1")
  show figure.where(kind:image):set figure(supplement:[],numbering:n=>"第"+str(n)+"図")
  show figure.where(kind:table):set figure(supplement:[],numbering:n=>"第"+str(n)+"表")
  show figure.where(kind:table):set figure.caption(position:top)
  set table(stroke:(x:none,y:.5pt),inset:4pt)
  let row(label,c)={
    set par(first-line-indent:0pt,justify:false)
    block(width:100%,sticky:true,[#label])
    if has(c){block(width:100%,c)}
  }
  let section0(title,body)={
    heading(numbering:none,outlined:false,bookmarked:false,level:1,title)
    body
  }
  let title-page()={
    row([⑴ 投稿論文種別（和）：],if g("article_type",d:"original")=="review"{[展望論文]}else{[原著論文]})
    row([⑵ 標題（和・英）：],[#meta.title #if has(g("title_en")){linebreak();g("title_en")}])
    if not meta.is_blind{
      row([⑶ 執筆者名（和・英）：],authors.map(a=>[ #a.name #if has(a.at("name_en",default:"")){[\/ #a.name_en]}]).join(linebreak()))
      row([⑷ 所属機関（和・英）：],authors.map(a=>[ #a.name： #for u in a.at("affiliation_list",default:()){[#u.name#if has(u.at("name_en",default:"")){[\/ #u.name_en]}　]} ]).join(linebreak()))
      row([⑸ 住所（和・英）：],[#g("first_author_address")#if has(g("first_author_address_en")){linebreak();g("first_author_address_en")}])
      row([⑹ メールアドレス：],authors.map(a=>a.at("email",default:"")).filter(has).join(linebreak()))
      row([⑺ ORCID iD：],authors.map(a=>if has(a.at("orcid",default:"")){a.name+": "+a.orcid}).filter(has).join(linebreak()))
      row([⑻ 英文校閲のチェック者・機関名またはAI・機械翻訳サービス名：],g("english_editing"))
    }
  }
  let abstract()={
    section0([要旨],{
      row([和文],s("abstract"))
      for (n,k) in (([【目的】],"abstract-purpose"),([【方法】],"abstract-methods"),([【結果】],"abstract-results")){if g("article_type",d:"original")=="original" or k in ("abstract-purpose","abstract-en-purpose") or has(s(k)){row(n,s(k))}}
      row([英文],s("abstract-en"))
      for (n,k) in (([Purpose],"abstract-en-purpose"),([Methods],"abstract-en-methods"),([Results],"abstract-en-results")){if g("article_type",d:"original")=="original" or k in ("abstract-purpose","abstract-en-purpose") or has(s(k)){row(n,s(k))}}
      if meta.keywords_list.len()>0{row([キーワード：],meta.keywords_list.join("，"))}
      if meta.keywords_en_list.len()>0{row([Keywords:],meta.keywords_en_list.join(", "))}
    })
  }
  let ai(level:2)=if has(s(if meta.is_blind{"ai-disclosure-blind"}else{"ai-disclosure"})){
    heading(level:level,numbering:none,outlined:false)[AI 利用の開示]
    s(if meta.is_blind{"ai-disclosure-blind"}else{"ai-disclosure"})
  }
  let flow()={
    let c=s("body")
    let ns=if has(c){c.at("children",default:(c,))}else{()}
    let method-depth=none
    let done=false
    for e in ns{
      if e.func()==heading{
        let depth=e.at("depth",default:1)
        if method-depth!=none and depth<=method-depth and not done{ai(level:method-depth+1);done=true;method-depth=none}
        if not done and lower(number-text(e.body)) in ("方法","研究方法","methods","methodology"){method-depth=depth}
      }
      e
    }
    if not done{ai(level:if method-depth!=none{method-depth+1}else{1})}
  }
  let end-counter=counter("lis-end")
  show footnote.entry:f=>context{if not query(<lis-endnote>).any(e=>e.value.loc==f.note.location()) and not query(<lis-hidden-note>).any(e=>e.value==f.note.location()){f}}
  let note-flow(c)={
    show footnote:f=>context{
      end-counter.step()
      context{
        let n=end-counter.get().first()
        [#metadata((n:n,body:f.body,loc:f.location()))<lis-endnote>#link(label("lis-note-"+str(n)),super(str(n)))]
      }
    }
    c
  }
  let notes()=context{
    section0([注],{
      for e in query(<lis-endnote>).map(x=>x.value){
        block([#metadata(none)#label("lis-note-"+str(e.n))#str(e.n)) #e.body])
      }
      if has(s("notes")){s("notes")}
    })
  }
  let bib()=section0([引用文献],if has(s("bibliography")){render-bib(s("bibliography"),size:10.5pt,leading:6.25pt,entry-spacing:6.25pt,hanging-indent:2em)})
  let harvest(c,main:false)=if has(c){
    show selector(figure.where(kind:image)).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let data=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:[])}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,body:data.body,title:data.title,note:data.note,translated:data.translated,footnotes:data.footnotes))<lis-art>])
      if main and n!=none{block(width:100%,align(center,[【#n】]))}
    }
    show table:t=>{
      counter(figure.where(kind:table)).step()
      context{
        let n="第"+str(counter(figure.where(kind:table)).get().first())+"表"
        pdf.artifact([#metadata((kind:table,n:n,body:t,title:none,note:none,translated:none,footnotes:[]))<lis-art>])
        if main{pdf.artifact(block(width:100%,align(center,[【#n】])))}
      }
    }
    if main{c}
    else{
      set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<lis-hidden-note>])}
      pdf.artifact(c)
    }
  }
  let art-tail()=context{
    let items=query(<lis-art>).map(x=>x.value)
    if items.len()>0{pagebreak(weak:true);heading(numbering:none,outlined:false)[図・表]}
    for a in items{
      let cap=[#a.n #if a.title!=none{a.title}]
      if a.kind==table{block(width:100%,sticky:true,align(center,cap))}
      align(center,a.body)
      if a.kind==image{block(width:100%,align(center,cap))}
      if a.translated!=none{block(a.translated)}
      if a.note!=none{block(a.note)}
      a.footnotes
    }
  }
  let appendix()=if has(s("appendix")){
    let doc=s("appendix")
    let ns=doc.at("children",default:(doc,))
    let cuts=range(ns.len()).filter(i=>ns.at(i).func()==heading and ns.at(i).at("depth",default:1)==1)
    counter(heading).update(0)
    set heading(numbering:(..n)=>if n.pos().len()==1{"付録 "+numbering("A",n.pos().first())}else{numbering("A.1",..n.pos())},supplement:[],outlined:false)
    let section(c,l)={
      for k in (image,table){counter(figure.where(kind:k)).update(0)}
      counter(math.equation).update(0)
      show figure.where(kind:image):set figure(numbering:n=>"第"+l+str(n)+"図")
      show figure.where(kind:table):set figure(numbering:n=>"第"+l+str(n)+"表")
      c
    }
    if cuts.len()==0{heading[付録];section(doc,"A")}
    else{for (i,start) in cuts.enumerate(){let stop=cuts.at(i+1,default:ns.len());ns.at(start);section(((if i==0{ns.slice(0,start)}else{()})+ns.slice(start+1,stop)).join(),numbering("A",i+1))}}
  }
  let hidden-appendix(c)=if has(c){
    set heading(bookmarked:false,outlined:false)
    show selector(text).or(heading).or(figure).or(table).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<lis-hidden-note>])}
    pdf.artifact(c)
  }
  if part=="figures-appendices"{harvest(s("body"));harvest(s("figures"));harvest(s("tables"));art-tail();if has(s("appendix")){pagebreak(weak:true);show:oni-figures;appendix()};return}
  title-page()
  pagebreak()
  abstract()
  pagebreak()
  outline(title:[目次],depth:2)
  pagebreak()
  counter(page).update(1)
  set page(numbering:"1",number-align:bottom+center)
  {
    set par.line(numbering:if g("line_numbers",d:true){"1"}else{none},numbering-scope:"page",number-align:left,number-clearance:8pt)
    show par.line:set text(size:8pt)
    note-flow(harvest(flow(),main:true))
    harvest(s("figures"),main:true);harvest(s("tables"),main:true)
    notes()
    bib()
  }
  if part=="complete"{art-tail();if has(s("appendix")){pagebreak(weak:true);show:oni-figures;appendix()}}
  else{
    if has(s("appendix")){hidden-appendix(appendix())}
    if has(s("appendix")) or has(s("figures")) or has(s("tables")){block([図・表・付録は別ファイルとして提出します。])}
  }
}
